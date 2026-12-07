package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书业务接口
 */
public interface BookService {

    Result add(Book book);

    Result update(Book book);

    Result updateStatus(int bookId, int status);

    Result delete(int bookId);

    List<Book> list(String keyword);

    Book getById(int bookId);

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
