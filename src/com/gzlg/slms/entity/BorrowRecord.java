package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 借阅记录实体，对应表 borrow_record
 * 含非表字段 readerName / bookTitle / isbn，仅用于关联查询结果展示
 */
public class BorrowRecord implements Serializable {
    private static final long serialVersionUID = 1L;

    private int borrowId;        // 借阅ID
    private int readerId;        // 读者ID
    private int bookId;          // 图书ID
    private Date borrowDate;     // 借出时间
    private Date dueDate;        // 应还时间
    private Date returnDate;     // 实际归还时间
    private int renewCount;      // 续借次数
    private int status;          // 1借出/2已还/3逾期未还

    // 非表字段：关联查询展示用
    private String readerName;   // 读者姓名
    private String bookTitle;    // 书名
    private String isbn;         // ISBN

    public int getBorrowId() {
        return borrowId;
    }

    public void setBorrowId(int borrowId) {
        this.borrowId = borrowId;
    }

    public int getReaderId() {
        return readerId;
    }

    public void setReaderId(int readerId) {
        this.readerId = readerId;
    }

    public int getBookId() {
        return bookId;
    }

    public void setBookId(int bookId) {
        this.bookId = bookId;
    }

    public Date getBorrowDate() {
        return borrowDate;
    }

    public void setBorrowDate(Date borrowDate) {
        this.borrowDate = borrowDate;
    }

    public Date getDueDate() {
        return dueDate;
    }

    public void setDueDate(Date dueDate) {
        this.dueDate = dueDate;
    }

    public Date getReturnDate() {
        return returnDate;
    }

    public void setReturnDate(Date returnDate) {
        this.returnDate = returnDate;
    }

    public int getRenewCount() {
        return renewCount;
    }

    public void setRenewCount(int renewCount) {
        this.renewCount = renewCount;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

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
}
