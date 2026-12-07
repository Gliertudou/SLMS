package com.gzlg.slms.common;

import java.io.Serializable;
import java.util.Date;

/**
 * 逾期未还清单条目（组员D：统计报表用）
 */
public class OverdueItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private String readerName;  // 读者姓名
    private String bookTitle;   // 书名
    private String isbn;        // ISBN
    private Date dueDate;       // 应还日期
    private int overdueDays;    // 逾期天数

    public String getReaderName() {
        return readerName;
    }

    public void setReaderName(String readerName) {
        this.readerName = readerName;
    }

    public String getBookTitle() {
        return bookTitle;
    }

    public void setBookTitle(String bookTitle) {
        this.bookTitle = bookTitle;
    }

    public String getIsbn() {
        return isbn;
    }

    public void setIsbn(String isbn) {
        this.isbn = isbn;
    }

    public Date getDueDate() {
        return dueDate;
    }

    public void setDueDate(Date dueDate) {
        this.dueDate = dueDate;
    }

    public int getOverdueDays() {
        return overdueDays;
    }

    public void setOverdueDays(int overdueDays) {
        this.overdueDays = overdueDays;
    }
}
