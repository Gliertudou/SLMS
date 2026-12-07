package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 预约实体，对应表 reservation
 * 含非表字段 readerName / bookTitle / isbn，仅用于关联查询结果展示
 */
public class Reservation implements Serializable {
    private static final long serialVersionUID = 1L;

    private int reservationId;   // 预约ID
    private int readerId;        // 读者ID
    private int bookId;          // 图书ID
    private Date reserveTime;    // 预约时间
    private int status;          // 1等待/2已通知/3已取消/4已完成
    private Date notifyTime;     // 通知时间

    // 非表字段：关联查询展示用
    private String readerName;   // 读者姓名
    private String bookTitle;    // 书名
    private String isbn;         // ISBN
    private int waitingAhead;    // 排队位置：前面还有几人（仅 status=1 等待中时有效）

    public int getReservationId() {
        return reservationId;
    }

    public void setReservationId(int reservationId) {
        this.reservationId = reservationId;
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

    public Date getReserveTime() {
        return reserveTime;
    }

    public void setReserveTime(Date reserveTime) {
        this.reserveTime = reserveTime;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getNotifyTime() {
        return notifyTime;
    }

    public void setNotifyTime(Date notifyTime) {
        this.notifyTime = notifyTime;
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

    public int getWaitingAhead() {
        return waitingAhead;
    }

    public void setWaitingAhead(int waitingAhead) {
        this.waitingAhead = waitingAhead;
    }
}
