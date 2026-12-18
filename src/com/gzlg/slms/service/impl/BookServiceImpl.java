package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.dao.impl.BookDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.BookService;

import java.util.ArrayList;
import java.util.List;

/**
 * 图书业务实现（组员B：检索/详情；组员C：后台 CRUD/藏量）
 */
public class BookServiceImpl implements BookService {

    private final BookDao bookDao = new BookDaoImpl();

    // ==================== 组员B：读者端检索 ====================

    @Override
    public PageBean<Book> search(String title, String author, String category,
                                 boolean onlyAvailable, int pageNo) {
        String t = normalize(title);
        String a = normalize(author);
        String c = normalize(category);

        int totalCount = bookDao.countSearch(t, a, c, onlyAvailable);
        // 先按总数纠偏页码，再用纠偏后的页码算 OFFSET，避免越界页查不到数据
        int fixedPageNo = PageBean.normalizePageNo(pageNo, PAGE_SIZE, totalCount);

        List<Book> list = new ArrayList<Book>();
        if (totalCount > 0) {
            int offset = (fixedPageNo - 1) * PAGE_SIZE;
            list = bookDao.search(t, a, c, onlyAvailable, offset, PAGE_SIZE);
        }
        return new PageBean<Book>(fixedPageNo, PAGE_SIZE, totalCount, list);
    }

    @Override
    public List<String> listCategories() {
        return bookDao.listCategories();
    }

    @Override
    public Book findById(int bookId) {
        if (bookId <= 0) {
            return null;
        }
        return bookDao.findById(bookId);
    }

    // ==================== 组员C：后台 CRUD/藏量 ====================

    @Override
    public Result add(Book book) {
        if (book.getIsbn() == null || book.getIsbn().trim().isEmpty()) {
            return Result.fail("ISBN不能为空");
        }
        if (book.getTitle() == null || book.getTitle().trim().isEmpty()) {
            return Result.fail("书名不能为空");
        }
        if (book.getTotalCopies() < 1) {
            return Result.fail("总藏量必须大于0");
        }
        book.setIsbn(book.getIsbn().trim());
        book.setTitle(book.getTitle().trim());
        if (bookDao.findByIsbn(book.getIsbn()) != null) {
            return Result.fail("该ISBN已存在");
        }
        // 新增图书默认上架，无在借，可借数 = 总藏量
        book.setBorrowedCount(0);
        book.setAvailableCount(book.getTotalCopies());
        book.setStatus(1);
        int id = bookDao.insert(book);
        if (id <= 0) {
            return Result.fail("新增失败");
        }
        book.setBookId(id);
        return Result.ok(book);
    }

    @Override
    public Result update(Book book) {
        if (book.getBookId() <= 0) {
            return Result.fail("图书ID无效");
        }
        Book old = bookDao.findById(book.getBookId());
        if (old == null) {
            return Result.fail("图书不存在");
        }
        if (old.getStatus() == 2) {
            return Result.fail("该图书已删除，无法修改");
        }
        if (book.getIsbn() == null || book.getIsbn().trim().isEmpty()) {
            return Result.fail("ISBN不能为空");
        }
        if (book.getTitle() == null || book.getTitle().trim().isEmpty()) {
            return Result.fail("书名不能为空");
        }
        book.setIsbn(book.getIsbn().trim());
        book.setTitle(book.getTitle().trim());
        // ISBN 唯一性校验（排除自身）
        Book byIsbn = bookDao.findByIsbn(book.getIsbn());
        if (byIsbn != null && byIsbn.getBookId() != book.getBookId()) {
            return Result.fail("该ISBN已存在");
        }
        if (book.getTotalCopies() < 1) {
            return Result.fail("总藏量必须大于0");
        }
        // 总藏量不得小于在借数量
        if (book.getTotalCopies() < old.getBorrowedCount()) {
            return Result.fail("总藏量不得小于在借数量（当前在借 " + old.getBorrowedCount() + " 本）");
        }
        // 保留在借数量不变，重算可借数量
        book.setBorrowedCount(old.getBorrowedCount());
        book.setAvailableCount(book.getTotalCopies() - old.getBorrowedCount());
        // 未上传新封面时保留原封面
        if (book.getCover() == null || book.getCover().trim().isEmpty()) {
            book.setCover(old.getCover());
        }
        if (bookDao.update(book) <= 0) {
            return Result.fail("修改失败");
        }
        return Result.ok(book);
    }

    @Override
    public Result updateStatus(int bookId, int status) {
        if (status != 0 && status != 1) {
            return Result.fail("状态参数非法");
        }
        Book old = bookDao.findById(bookId);
        if (old == null) {
            return Result.fail("图书不存在");
        }
        if (old.getStatus() == 2) {
            return Result.fail("该图书已删除，无法上下架");
        }
        if (bookDao.updateStatus(bookId, status) <= 0) {
            return Result.fail("操作失败");
        }
        return Result.ok();
    }

    @Override
    public Result delete(int bookId) {
        Book old = bookDao.findById(bookId);
        if (old == null) {
            return Result.fail("图书不存在");
        }
        if (old.getStatus() == 2) {
            return Result.fail("该图书已删除");
        }
        if (bookDao.countActiveBorrows(bookId) > 0) {
            return Result.fail("该书存在在借记录，禁止删除");
        }
        // 有关联历史记录（借阅/预约/评论）时受外键约束不能物理删除，改为逻辑删除（status=2），
        // 保留历史数据并自动取消该书待处理预约；全新且无关联记录的书直接物理删除
        int refs = bookDao.countReferences(bookId);
        if (refs < 0) {
            return Result.fail("删除失败");
        }
        if (refs == 0) {
            if (bookDao.delete(bookId) <= 0) {
                return Result.fail("删除失败");
            }
        } else {
            if (bookDao.logicalDelete(bookId) <= 0) {
                return Result.fail("删除失败");
            }
        }
        return Result.ok();
    }

    @Override
    public List<Book> list(String keyword) {
        return bookDao.findByKeyword(keyword);
    }

    @Override
    public Result increaseStock(int bookId, int quantity) {
        if (quantity < 1) {
            return Result.fail("增加数量必须大于0");
        }
        Book old = bookDao.findById(bookId);
        if (old == null) {
            return Result.fail("图书不存在");
        }
        if (old.getStatus() == 2) {
            return Result.fail("该图书已删除，无法增加藏量");
        }
        int newTotal = old.getTotalCopies() + quantity;
        int newAvail = newTotal - old.getBorrowedCount();
        // 增加藏量不改变上下架状态
        if (bookDao.updateStock(bookId, newTotal, newAvail, old.getStatus()) <= 0) {
            return Result.fail("增加藏量失败");
        }
        return Result.ok();
    }

    @Override
    public Result reportLoss(int bookId) {
        return reduceStock(bookId, "遗失");
    }

    @Override
    public Result reportDamage(int bookId) {
        return reduceStock(bookId, "损坏");
    }

    /**
     * 遗失/报损公共逻辑：核减 1 本总藏量与可借数量，可借数量不得为负；
     * 核减后总藏量为 0 时自动下架。
     */
    private Result reduceStock(int bookId, String type) {
        Book old = bookDao.findById(bookId);
        if (old == null) {
            return Result.fail("图书不存在");
        }
        if (old.getStatus() == 2) {
            return Result.fail("该图书已删除，无法登记" + type);
        }
        // 只能在有可借（在架）图书时登记遗失/损坏；在借图书的遗失走借还柜台
        if (old.getAvailableCount() < 1) {
            return Result.fail("无可借图书，无法登记" + type + "（在借图书请走借还柜台）");
        }
        int newTotal = old.getTotalCopies() - 1;
        int newAvail = newTotal - old.getBorrowedCount();
        // 总藏量核减为 0 时自动下架，避免 0 库存图书仍显示上架可借
        int status = newTotal == 0 ? 0 : old.getStatus();
        if (bookDao.updateStock(bookId, newTotal, newAvail, status) <= 0) {
            return Result.fail("登记" + type + "失败");
        }
        return Result.ok();
    }

    private String normalize(String keyword) {
        return keyword == null ? "" : keyword.trim();
    }
}
