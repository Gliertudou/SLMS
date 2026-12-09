package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.BorrowItem;
import com.gzlg.slms.common.BorrowQuota;
import com.gzlg.slms.common.BorrowRule;
import com.gzlg.slms.common.FineRule;
import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.dao.BorrowDao;
import com.gzlg.slms.dao.ReaderCreditDao;
import com.gzlg.slms.dao.impl.BookDaoImpl;
import com.gzlg.slms.dao.impl.BorrowDaoImpl;
import com.gzlg.slms.dao.impl.ReaderCreditDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.entity.BorrowRecord;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BorrowService;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

/**
 * 借阅业务实现：借书五步校验 + 事务落库
 */
public class BorrowServiceImpl implements BorrowService {

    private final ReaderCreditDao readerCreditDao = new ReaderCreditDaoImpl();
    private final BookDao bookDao = new BookDaoImpl();
    private final BorrowDao borrowDao = new BorrowDaoImpl();

    @Override
    public Result borrow(int readerId, int bookId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (bookId <= 0) {
            return Result.fail("图书参数无效");
        }

        // 用数据库最新数据校验，不信任 Session 里可能过期的 Reader 对象
        Reader reader = readerCreditDao.findById(readerId);
        if (reader == null) {
            return Result.fail("读者不存在或已被注销");
        }
        Book book = bookDao.findById(bookId);
        if (book == null) {
            return Result.fail("图书不存在");
        }

        int inUse = borrowDao.countActiveByReader(readerId);
        Result check = checkReaderEligible(reader, inUse);
        if (!check.isSuccess()) {
            return check;
        }
        check = checkBookOnShelf(book);
        if (!check.isSuccess()) {
            return check;
        }

        // 第 4 步：该书可借数量
        if (book.getAvailableCount() <= 0) {
            return Result.fail("【无可借复本】《" + book.getTitle()
                    + "》当前可借数量为 0（已借完或为预约读者保留），可尝试预约");
        }

        check = checkDuplicateIsbn(readerId, book);
        if (!check.isSuccess()) {
            return check;
        }

        BorrowRecord record = buildRecord(readerId, bookId);
        // 事务：扣库存 + 插记录，任一失败整体回滚
        int borrowId = borrowDao.borrow(record);
        if (borrowId <= 0) {
            return Result.fail("借阅失败：该书刚被其他读者借完或数据异常，请刷新后重试");
        }

        record.setBorrowId(borrowId);
        record.setReaderName(reader.getName());
        record.setBookTitle(book.getTitle());
        record.setIsbn(book.getIsbn());

        // 借阅成功信用分奖励：每册 +1，每日上限 20（独立事务，失败不影响借书结果）
        int reward = borrowDao.addBorrowCreditReward(readerId, bookId);

        String dueText = new SimpleDateFormat("yyyy-MM-dd").format(record.getDueDate());
        Result result = Result.ok(record);
        result.setMsg("借阅成功：《" + book.getTitle() + "》，应还日期 " + dueText
                + (reward > 0 ? "，信用分 +" + reward : ""));
        return result;
    }

    @Override
    public Result borrowForReserved(int readerId, int bookId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (bookId <= 0) {
            return Result.fail("图书参数无效");
        }

        Reader reader = readerCreditDao.findById(readerId);
        if (reader == null) {
            return Result.fail("读者不存在或已被注销");
        }
        Book book = bookDao.findById(bookId);
        if (book == null) {
            return Result.fail("图书不存在");
        }

        int inUse = borrowDao.countActiveByReader(readerId);
        Result check = checkReaderEligible(reader, inUse);
        if (!check.isSuccess()) {
            return check;
        }
        check = checkBookOnShelf(book);
        if (!check.isSuccess()) {
            return check;
        }

        // 只有「已通知」的预约才代表有保留本可取；等待状态说明复本尚未归还
        int reservationId = borrowDao.findReservationId(readerId, bookId, 2);
        if (reservationId <= 0) {
            if (borrowDao.findReservationId(readerId, bookId, 1) > 0) {
                return Result.fail("您已预约《" + book.getTitle()
                        + "》，但复本尚未归还，请等待到馆通知后再取书");
            }
            return Result.fail("您没有《" + book.getTitle() + "》的有效预约，请走普通借阅");
        }

        check = checkDuplicateIsbn(readerId, book);
        if (!check.isSuccess()) {
            return check;
        }

        BorrowRecord record = buildRecord(readerId, bookId);
        // 保留本已不在 available_count 中，故只增加在借数，不扣可借数
        int borrowId = borrowDao.borrowReserved(record, reservationId);
        if (borrowId <= 0) {
            return Result.fail("预约取书失败：预约状态已变更或数据异常，请刷新后重试");
        }

        record.setBorrowId(borrowId);
        record.setReaderName(reader.getName());
        record.setBookTitle(book.getTitle());
        record.setIsbn(book.getIsbn());

        // 借阅成功信用分奖励：每册 +1，每日上限 20（独立事务，失败不影响借书结果）
        int reward = borrowDao.addBorrowCreditReward(readerId, bookId);

        Result result = Result.ok(record);
        result.setMsg("预约取书成功：《" + book.getTitle() + "》，应还日期 "
                + new SimpleDateFormat("yyyy-MM-dd").format(record.getDueDate()) + "（预约已完成）"
                + (reward > 0 ? "，信用分 +" + reward : ""));
        return result;
    }

    /**
     * 第 1-3 步：可用额度 → 信用档位 → 停借状态
     */
    private Result checkReaderEligible(Reader reader, int inUse) {
        int maxBorrow = BorrowRule.maxBorrow(reader.getCreditScore());

        // 第 1 步：可用额度（档位上限为 0 的情况交由第 2 步给出更准确的原因）
        if (maxBorrow > 0 && inUse >= maxBorrow) {
            return Result.fail("【额度不足】信用档位（" + BorrowRule.levelName(reader.getCreditScore())
                    + "）最多可借 " + maxBorrow + " 本，当前已借 " + inUse + " 本，请先归还后再借");
        }

        // 第 2 步：信用档位
        if (maxBorrow <= 0) {
            return Result.fail("【信用档位不足】当前信用分 " + reader.getCreditScore()
                    + "，低于可借阅最低分 " + BorrowRule.MIN_CREDIT + "，请先修复信用");
        }

        // 第 3 步：停借状态
        if (reader.getStatus() == 0) {
            return Result.fail("【账号停借】您的账号已被停借，请联系图书馆管理员处理");
        }
        if (reader.getStatus() == 2) {
            return Result.fail("【账号注销】该账号已注销，无法借阅");
        }
        if (reader.getStatus() != 1) {
            return Result.fail("【账号状态异常】账号状态为 " + reader.getStatus() + "，无法借阅");
        }
        return Result.ok();
    }

    /**
     * 第 4 步中与复本数无关的部分：图书必须上架
     */
    private Result checkBookOnShelf(Book book) {
        if (book.getStatus() != 1) {
            return Result.fail("【不可借】《" + book.getTitle() + "》已下架，暂不可借阅");
        }
        return Result.ok();
    }

    /**
     * 第 5 步：本人是否已借同一 ISBN 未还
     */
    private Result checkDuplicateIsbn(int readerId, Book book) {
        if (book.getIsbn() != null && borrowDao.existsActiveSameIsbn(readerId, book.getIsbn())) {
            return Result.fail("【重复借阅】您已借阅同一 ISBN（" + book.getIsbn()
                    + "）的图书且尚未归还，不能重复借阅");
        }
        return Result.ok();
    }

    /**
     * 组装借阅记录（借期 30 天）
     */
    private BorrowRecord buildRecord(int readerId, int bookId) {
        Date now = new Date();
        Calendar cal = Calendar.getInstance();
        cal.setTime(now);
        cal.add(Calendar.DAY_OF_MONTH, BorrowRule.LOAN_DAYS);

        BorrowRecord record = new BorrowRecord();
        record.setReaderId(readerId);
        record.setBookId(bookId);
        record.setBorrowDate(now);
        record.setDueDate(cal.getTime());
        record.setRenewCount(0);
        record.setStatus(1);
        return record;
    }

    @Override
    public BorrowQuota quota(int readerId) {
        if (readerId <= 0) {
            return null;
        }
        Reader reader = readerCreditDao.findById(readerId);
        if (reader == null) {
            return null;
        }
        return new BorrowQuota(readerId, reader.getCreditScore(),
                borrowDao.countActiveByReader(readerId), reader.getStatus());
    }

    @Override
    public PageBean<BorrowItem> pageMyBorrows(int readerId, int pageNo) {
        int totalCount = borrowDao.countByReader(readerId);
        int fixedPageNo = PageBean.normalizePageNo(pageNo, PAGE_SIZE, totalCount);

        List<BorrowItem> items = new ArrayList<BorrowItem>();
        if (totalCount > 0) {
            int offset = (fixedPageNo - 1) * PAGE_SIZE;
            List<BorrowRecord> records = borrowDao.findByReader(readerId, offset, PAGE_SIZE);
            Date now = new Date();
            for (BorrowRecord r : records) {
                // 已归还按归还日期结算，未归还按当前时间预估
                Date end = (r.getStatus() == 2 && r.getReturnDate() != null) ? r.getReturnDate() : now;
                int overdueDays = FineRule.overdueDays(r.getDueDate(), end);

                // 续借可用性：与 renew() 的校验顺序保持一致，仅用于页面按钮显隐
                boolean renewAllowed = false;
                String renewHint;
                if (r.getStatus() == 2) {
                    renewHint = "已归还，无需续借";
                } else if (overdueDays > 0) {
                    renewHint = "已逾期，请先归还并缴纳罚金";
                } else if (r.getRenewCount() >= BorrowRule.MAX_RENEW) {
                    renewHint = "续借次数已达上限（" + BorrowRule.MAX_RENEW + " 次）";
                } else if (borrowDao.existsActiveReservation(r.getBookId())) {
                    renewHint = "该书已有读者预约，不能续借";
                } else {
                    renewAllowed = true;
                    renewHint = "可续借 " + BorrowRule.RENEW_DAYS + " 天";
                }
                items.add(new BorrowItem(r, overdueDays, FineRule.amount(overdueDays),
                        renewAllowed, renewHint));
            }
        }
        return new PageBean<BorrowItem>(fixedPageNo, PAGE_SIZE, totalCount, items);
    }

    @Override
    public Result returnBook(int readerId, int borrowId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (borrowId <= 0) {
            return Result.fail("还书参数无效");
        }

        // 归属校验：只能归还本人记录；不存在与越权归并为同一提示，避免探测他人记录
        BorrowRecord record = borrowDao.findByIdAndReader(borrowId, readerId);
        if (record == null) {
            return Result.fail("借阅记录不存在或不属于当前读者");
        }
        return doReturn(record);
    }

    @Override
    public Result returnByBorrowId(int borrowId) {
        if (borrowId <= 0) {
            return Result.fail("还书参数无效");
        }
        BorrowRecord record = borrowDao.findById(borrowId);
        if (record == null) {
            return Result.fail("借阅记录不存在");
        }
        return doReturn(record);
    }

    /**
     * 还书主体：读者自助还书与柜台代还共用（归属校验由调用方完成）
     */
    private Result doReturn(BorrowRecord record) {
        int borrowId = record.getBorrowId();
        if (record.getStatus() == 2) {
            return Result.fail("《" + record.getBookTitle() + "》已归还，请勿重复操作");
        }

        Date now = new Date();
        int overdueDays = FineRule.overdueDays(record.getDueDate(), now);
        BigDecimal fine = FineRule.amount(overdueDays);
        // 同一借阅记录已有罚金（如预置测试数据）时不再重复生成
        boolean fineExists = borrowDao.existsFine(borrowId);

        record.setReturnDate(now);
        record.setStatus(2);

        String fineReason = "《" + record.getBookTitle() + "》逾期" + overdueDays
                + "天，" + FineRule.desc();

        int code = borrowDao.returnBook(record, fineExists ? null : fine, fineReason);
        if (code == BorrowDao.RETURN_FAIL) {
            return Result.fail("还书失败：记录状态已变更，请刷新后重试");
        }

        StringBuilder msg = new StringBuilder("归还成功：《").append(record.getBookTitle()).append("》");
        if (overdueDays > 0) {
            msg.append("，逾期 ").append(overdueDays).append(" 天");
            if (fineExists) {
                msg.append("，该借阅已有罚金记录，本次不再重复生成");
            } else {
                msg.append("，产生罚金 ").append(fine.toPlainString()).append(" 元（待缴纳）");
            }
        } else {
            msg.append("，未逾期");
        }
        if (code > 0) {
            msg.append("；该书存在等待预约，已通知队首读者，该复本转为预约保留");
        }

        Result result = Result.ok(record);
        result.setMsg(msg.toString());
        return result;
    }

    @Override
    public Result renew(int readerId, int borrowId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (borrowId <= 0) {
            return Result.fail("续借参数无效");
        }

        BorrowRecord record = borrowDao.findByIdAndReader(borrowId, readerId);
        if (record == null) {
            return Result.fail("借阅记录不存在或不属于当前读者");
        }
        if (record.getStatus() == 2) {
            return Result.fail("《" + record.getBookTitle() + "》已归还，无需续借");
        }
        if (record.getStatus() == 3) {
            return Result.fail("【已逾期】《" + record.getBookTitle()
                    + "》逾期未还，不能续借，请先归还并缴纳罚金");
        }
        if (record.getStatus() != 1) {
            return Result.fail("当前记录状态不可续借");
        }

        // 未逾期：按自然日计算，应还日当天不算逾期
        int overdueDays = FineRule.overdueDays(record.getDueDate(), new Date());
        if (overdueDays > 0) {
            return Result.fail("《" + record.getBookTitle() + "》已逾期 " + overdueDays
                    + " 天，不能续借，请先归还并缴纳罚金");
        }

        // 续借次数上限
        if (record.getRenewCount() >= BorrowRule.MAX_RENEW) {
            return Result.fail("《" + record.getBookTitle() + "》已续借 " + record.getRenewCount()
                    + " 次，达到上限（" + BorrowRule.MAX_RENEW + " 次），请按时归还");
        }

        // 无有效预约（等待 / 已通知）
        if (borrowDao.existsActiveReservation(record.getBookId())) {
            return Result.fail("《" + record.getBookTitle()
                    + "》已有读者预约，不能续借，请按时归还以便通知预约读者");
        }

        // 原到期日基础上延长
        Calendar cal = Calendar.getInstance();
        cal.setTime(record.getDueDate());
        cal.add(Calendar.DAY_OF_MONTH, BorrowRule.RENEW_DAYS);
        Date newDueDate = cal.getTime();

        // 条件更新：status=1 且 renew_count < 上限，防重复点击/并发续借
        if (!borrowDao.renew(borrowId, readerId, newDueDate, BorrowRule.MAX_RENEW)) {
            return Result.fail("续借失败：记录状态已变更或已达续借上限，请刷新后重试");
        }

        record.setDueDate(newDueDate);
        record.setRenewCount(record.getRenewCount() + 1);

        Result result = Result.ok(record);
        result.setMsg("续借成功：《" + record.getBookTitle() + "》第 " + record.getRenewCount()
                + " 次续借，新到期日 "
                + new SimpleDateFormat("yyyy-MM-dd").format(newDueDate));
        return result;
    }
}
