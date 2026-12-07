package com.gzlg.slms.common;

import com.gzlg.slms.entity.BorrowRecord;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 我的借阅列表行数据：借阅记录 + 由应还/归还日期推导的逾期天数与罚金
 * （不修改 A 的 BorrowRecord 实体，避免公共类冲突）
 */
public class BorrowItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private final BorrowRecord record;
    private final int overdueDays;
    private final BigDecimal fine;
    private final boolean renewAllowed;
    private final String renewHint;

    public BorrowItem(BorrowRecord record, int overdueDays, BigDecimal fine,
                      boolean renewAllowed, String renewHint) {
        this.record = record;
        this.overdueDays = overdueDays;
        this.fine = fine;
        this.renewAllowed = renewAllowed;
        this.renewHint = renewHint;
    }

    public BorrowRecord getRecord() {
        return record;
    }

    public int getOverdueDays() {
        return overdueDays;
    }

    public BigDecimal getFine() {
        return fine;
    }

    /**
     * 当前记录是否允许续借（按钮是否可点），不能续借时原因见 renewHint
     */
    public boolean isRenewAllowed() {
        return renewAllowed;
    }

    public String getRenewHint() {
        return renewHint;
    }

    /**
     * 是否已归还（status=2）
     */
    public boolean isReturned() {
        return record != null && record.getStatus() == 2;
    }
}
