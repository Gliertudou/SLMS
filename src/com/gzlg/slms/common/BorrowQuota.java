package com.gzlg.slms.common;

import java.io.Serializable;

/**
 * 读者借阅额度快照（由 credit_score + 未还记录数实时推导，不落库）
 * 借书五步校验、柜台代借展示额度、我的借阅页均可复用
 */
public class BorrowQuota implements Serializable {
    private static final long serialVersionUID = 1L;

    private int readerId;
    private int creditScore;   // 当前信用分
    private String levelName;  // 信用档位名称
    private int maxBorrow;     // 档位最多可借
    private int inUse;         // 当前在借（含逾期未还）
    private int available;     // 剩余可借 = maxBorrow - inUse（不小于0）
    private int status;        // 账号状态：1正常/0冻结(停借)/2注销

    public BorrowQuota(int readerId, int creditScore, int inUse) {
        this(readerId, creditScore, inUse, 1);
    }

    public BorrowQuota(int readerId, int creditScore, int inUse, int status) {
        this.readerId = readerId;
        this.creditScore = creditScore;
        this.inUse = inUse;
        this.status = status;
        this.levelName = BorrowRule.levelName(creditScore);
        this.maxBorrow = BorrowRule.maxBorrow(creditScore);
        this.available = Math.max(maxBorrow - inUse, 0);
    }

    public int getReaderId() {
        return readerId;
    }

    public int getCreditScore() {
        return creditScore;
    }

    public String getLevelName() {
        return levelName;
    }

    public int getMaxBorrow() {
        return maxBorrow;
    }

    public int getInUse() {
        return inUse;
    }

    public int getAvailable() {
        return available;
    }

    public int getStatus() {
        return status;
    }
}
