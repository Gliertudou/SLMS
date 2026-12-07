package com.gzlg.slms.common;

import java.io.Serializable;

/**
 * 借阅排行条目（组员D：统计报表用）
 */
public class BorrowRank implements Serializable {
    private static final long serialVersionUID = 1L;

    private String title;       // 书名
    private String isbn;        // ISBN
    private int borrowCount;    // 借阅次数

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getIsbn() {
        return isbn;
    }

    public void setIsbn(String isbn) {
        this.isbn = isbn;
    }

    public int getBorrowCount() {
        return borrowCount;
    }

    public void setBorrowCount(int borrowCount) {
        this.borrowCount = borrowCount;
    }
}
