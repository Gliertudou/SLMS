package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书数据访问接口
 */
public interface BookDao {

    int insert(Book book);

    int update(Book book);

    int delete(int bookId);

    int updateStatus(int bookId, int status);

    Book findById(int bookId);

    Book findByIsbn(String isbn);

    List<Book> findByKeyword(String keyword);

    /**
     * 统计某图书的在借记录数（status=1借出 / 3逾期未还）
     */
    int countActiveBorrows(int bookId);

    /**
     * 更新藏量与状态（增加藏量/遗失登记/损坏报损时使用）
     */
    int updateStock(int bookId, int totalCopies, int availableCount, int status);
}
