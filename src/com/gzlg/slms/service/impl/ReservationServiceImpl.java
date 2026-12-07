package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.ReservationDao;
import com.gzlg.slms.dao.impl.ReservationDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.service.BookService;
import com.gzlg.slms.service.ReservationService;

import java.util.ArrayList;
import java.util.List;

/**
 * 读者端预约业务实现
 */
public class ReservationServiceImpl implements ReservationService {

    private final ReservationDao reservationDao = new ReservationDaoImpl();
    private final BookService bookService = new BookServiceImpl();

    @Override
    public Result reserve(int readerId, int bookId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (bookId <= 0) {
            return Result.fail("图书参数无效");
        }

        Book book = bookService.findById(bookId);
        if (book == null) {
            return Result.fail("图书不存在");
        }
        if (book.getStatus() != 1) {
            return Result.fail("【不可预约】《" + book.getTitle() + "》已下架，暂不可预约");
        }

        // 仅当可借数量为 0 时才允许预约
        if (book.getAvailableCount() > 0) {
            return Result.fail("《" + book.getTitle() + "》当前可借 " + book.getAvailableCount()
                    + " 本，可直接借阅，无需预约");
        }

        // 同一读者同一 ISBN 同时只允许 1 条有效预约（等待/已通知）
        Reservation existing = reservationDao.findActiveByReaderAndBook(readerId, bookId);
        if (existing != null) {
            String statusText = existing.getStatus() == 2 ? "已到书通知" : "等待中";
            return Result.fail("您已预约《" + book.getTitle() + "》（" + statusText + "），请勿重复预约");
        }

        Reservation rv = new Reservation();
        rv.setReaderId(readerId);
        rv.setBookId(bookId);
        rv.setStatus(1);
        int reservationId = reservationDao.insert(rv);
        if (reservationId <= 0) {
            return Result.fail("预约失败，请稍后重试");
        }

        rv.setReservationId(reservationId);
        rv.setBookTitle(book.getTitle());
        rv.setIsbn(book.getIsbn());

        int ahead = reservationDao.countWaitingAhead(reservationId);
        Result result = Result.ok(rv);
        if (ahead > 0) {
            result.setMsg("预约成功：《" + book.getTitle() + "》，前面还有 " + ahead + " 人");
        } else {
            result.setMsg("预约成功：《" + book.getTitle() + "》，您已排到队首，图书归还后将通知您");
        }
        return result;
    }

    @Override
    public List<Reservation> myReservations(int readerId) {
        if (readerId <= 0) {
            return new ArrayList<Reservation>();
        }
        List<Reservation> list = reservationDao.findByReader(readerId);
        for (Reservation rv : list) {
            // 仅「等待中」计算排队位置；其余状态无排队概念
            rv.setWaitingAhead(rv.getStatus() == 1
                    ? reservationDao.countWaitingAhead(rv.getReservationId()) : 0);
        }
        return list;
    }

    @Override
    public Result cancel(int readerId, int reservationId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (reservationId <= 0) {
            return Result.fail("预约参数无效");
        }

        Reservation rv = reservationDao.findById(reservationId);
        if (rv == null) {
            return Result.fail("预约记录不存在");
        }
        // 本人数据隔离：不属于当前读者的预约，提示与「不存在」一致，避免探测他人记录
        if (rv.getReaderId() != readerId) {
            return Result.fail("预约记录不存在或不属于当前读者");
        }
        if (rv.getStatus() != 1) {
            return Result.fail("仅「等待中」的预约可取消");
        }

        int updated = reservationDao.cancelWaiting(reservationId, readerId);
        if (updated <= 0) {
            return Result.fail("取消失败：预约状态已变更，请刷新后重试");
        }

        Result result = Result.ok();
        result.setMsg("已取消《" + rv.getBookTitle() + "》的预约，排队序号已重排");
        return result;
    }
}
