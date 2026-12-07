package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.dao.impl.BookDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.BookService;

import java.util.ArrayList;
import java.util.List;

/**
 * 图书业务实现
 */
public class BookServiceImpl implements BookService {

    private final BookDao bookDao = new BookDaoImpl();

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

    private String normalize(String keyword) {
        return keyword == null ? "" : keyword.trim();
    }
}
