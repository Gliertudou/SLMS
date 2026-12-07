package com.gzlg.slms.service;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书业务接口（组员B：检索/详情；组员C：后台 CRUD/藏量）
 */
public interface BookService {

    /** 检索结果每页条数 */
    int PAGE_SIZE = 10;

    // ==================== 组员B：读者端检索 ====================

    PageBean<Book> search(String title, String author, String category,
                          boolean onlyAvailable, int pageNo);

    List<String> listCategories();

    Book findById(int bookId);

    // ==================== 组员C：后台 CRUD/藏量 ====================

    Result add(Book book);

    Result update(Book book);

    Result updateStatus(int bookId, int status);

    Result delete(int bookId);

    List<Book> list(String keyword);

    /**
     * 增加藏量：total_copies += quantity，可借数量同步增加
     */
    Result increaseStock(int bookId, int quantity);

    /**
     * 遗失登记：核减 1 本总藏量与可借数量
     */
    Result reportLoss(int bookId);

    /**
     * 损坏报损：核减 1 本总藏量与可借数量
     */
    Result reportDamage(int bookId);
}
