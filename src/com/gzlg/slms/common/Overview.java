package com.gzlg.slms.common;

import java.io.Serializable;

/**
 * 后台首页数据概览（统计快照，供首页统计卡展示）
 */
public class Overview implements Serializable {
    private static final long serialVersionUID = 1L;

    private int bookCount;          // 在架图书数
    private int readerCount;        // 正常读者数
    private int borrowCount;        // 在借册数（含逾期）
    private int reservationCount;   // 待处理预约数
    private int unpaidFineCount;    // 未缴罚金笔数

    public int getBookCount() {
        return bookCount;
    }

    public void setBookCount(int bookCount) {
        this.bookCount = bookCount;
    }

    public int getReaderCount() {
        return readerCount;
    }

    public void setReaderCount(int readerCount) {
        this.readerCount = readerCount;
    }

    public int getBorrowCount() {
        return borrowCount;
    }

    public void setBorrowCount(int borrowCount) {
        this.borrowCount = borrowCount;
    }

    public int getReservationCount() {
        return reservationCount;
    }

    public void setReservationCount(int reservationCount) {
        this.reservationCount = reservationCount;
    }

    public int getUnpaidFineCount() {
        return unpaidFineCount;
    }

    public void setUnpaidFineCount(int unpaidFineCount) {
        this.unpaidFineCount = unpaidFineCount;
    }
}
