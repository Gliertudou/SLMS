package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.dao.CounterDao;
import com.gzlg.slms.dao.ReaderDao;
import com.gzlg.slms.dao.impl.BookDaoImpl;
import com.gzlg.slms.dao.impl.CounterDaoImpl;
import com.gzlg.slms.dao.impl.ReaderDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.entity.BorrowRecord;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BorrowService;
import com.gzlg.slms.service.CounterService;
import com.gzlg.slms.service.impl.BorrowServiceImpl;

import java.math.BigDecimal;
import java.util.List;

/**
 * 借还柜台业务实现
 */
public class CounterServiceImpl implements CounterService {

    private final BorrowService borrowService = new BorrowServiceImpl();
    private final CounterDao counterDao = new CounterDaoImpl();
    private final ReaderDao readerDao = new ReaderDaoImpl();
    private final BookDao bookDao = new BookDaoImpl();

    @Override
    public Result borrow(String cardNo, String isbn) {
        if (isBlank(cardNo) || isBlank(isbn)) {
            return Result.fail("卡号和ISBN不能为空");
        }
        Reader reader = readerDao.findByCardNo(cardNo.trim());
        if (reader == null) {
            return Result.fail("卡号不存在");
        }
        Book book = bookDao.findByIsbn(isbn.trim());
        if (book == null) {
            return Result.fail("该ISBN不存在");
        }
        // 复用组员B的借书五步校验与事务
        return borrowService.borrow(reader.getReaderId(), book.getBookId());
    }

    @Override
    public Result returnBook(int borrowId) {
        if (borrowId <= 0) {
            return Result.fail("借阅记录ID无效");
        }
        // 复用组员B的柜台代还（不校验归属）
        return borrowService.returnByBorrowId(borrowId);
    }

    @Override
    public List<BorrowRecord> findActiveByIsbn(String isbn) {
        return counterDao.findActiveByIsbn(isbn);
    }

    @Override
    public Result reportLoss(int borrowId, BigDecimal amount) {
        if (borrowId <= 0) {
            return Result.fail("借阅记录ID无效");
        }
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return Result.fail("赔偿金额必须大于0");
        }
        BorrowRecord rec = counterDao.findById(borrowId);
        if (rec == null) {
            return Result.fail("借阅记录不存在");
        }
        if (rec.getStatus() == 2) {
            return Result.fail("该记录已归还，无法登记遗失");
        }
        if (counterDao.reportLoss(borrowId, amount, "遗失赔偿") <= 0) {
            return Result.fail("遗失赔偿登记失败");
        }
        return Result.ok();
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
