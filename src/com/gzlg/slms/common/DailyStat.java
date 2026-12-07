package com.gzlg.slms.common;

import java.io.Serializable;

/**
 * 按日借还量条目（组员D：统计报表用）
 */
public class DailyStat implements Serializable {
    private static final long serialVersionUID = 1L;

    private String date;        // 日期 yyyy-MM-dd
    private int borrowCount;    // 当日借出量
    private int returnCount;    // 当日归还量

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public int getBorrowCount() {
        return borrowCount;
    }

    public void setBorrowCount(int borrowCount) {
        this.borrowCount = borrowCount;
    }

    public int getReturnCount() {
        return returnCount;
    }

    public void setReturnCount(int returnCount) {
        this.returnCount = returnCount;
    }
}
