package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 信用日志实体，对应表 credit_log
 * 含非表字段 readerName，仅用于关联查询结果展示
 */
public class CreditLog implements Serializable {
    private static final long serialVersionUID = 1L;

    private int logId;           // 日志ID
    private int readerId;        // 读者ID
    private int changeValue;     // 信用分变动(正负)
    private int creditAfter;     // 变动后信用分
    private String reason;       // 变动原因
    private Date createTime;     // 记录时间

    // 非表字段：关联查询展示用
    private String readerName;   // 读者姓名

    public int getLogId() {
        return logId;
    }

    public void setLogId(int logId) {
        this.logId = logId;
    }

    public int getReaderId() {
        return readerId;
    }

    public void setReaderId(int readerId) {
        this.readerId = readerId;
    }

    public int getChangeValue() {
        return changeValue;
    }

    public void setChangeValue(int changeValue) {
        this.changeValue = changeValue;
    }

    public int getCreditAfter() {
        return creditAfter;
    }

    public void setCreditAfter(int creditAfter) {
        this.creditAfter = creditAfter;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public String getReaderName() {
        return readerName;
    }

    public void setReaderName(String readerName) {
        this.readerName = readerName;
    }
}
