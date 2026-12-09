package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 罚金申诉实体，对应表 fine_appeal
 * 含非表字段 readerName / fineAmount / fineReason，仅用于关联查询结果展示
 */
public class FineAppeal implements Serializable {
    private static final long serialVersionUID = 1L;

    public static final int STATUS_PENDING = 0;   // 待处理
    public static final int STATUS_APPROVED = 1;  // 已通过（免除罚金）
    public static final int STATUS_REJECTED = 2;  // 已驳回

    private int appealId;        // 申诉ID
    private int fineId;          // 关联罚金ID
    private int readerId;        // 读者ID
    private String reason;       // 申诉理由
    private int status;          // 0待处理/1通过/2驳回
    private String handleNote;   // 处理意见
    private Date createTime;     // 提交时间
    private Date handleTime;     // 处理时间

    // 非表字段：关联查询展示用
    private String readerName;    // 读者姓名
    private String fineReason;    // 罚金原因
    private String fineAmount;    // 罚金金额（字符串展示用）

    public int getAppealId() {
        return appealId;
    }

    public void setAppealId(int appealId) {
        this.appealId = appealId;
    }

    public int getFineId() {
        return fineId;
    }

    public void setFineId(int fineId) {
        this.fineId = fineId;
    }

    public int getReaderId() {
        return readerId;
    }

    public void setReaderId(int readerId) {
        this.readerId = readerId;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getHandleNote() {
        return handleNote;
    }

    public void setHandleNote(String handleNote) {
        this.handleNote = handleNote;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getHandleTime() {
        return handleTime;
    }

    public void setHandleTime(Date handleTime) {
        this.handleTime = handleTime;
    }

    public String getReaderName() {
        return readerName;
    }

    public void setReaderName(String readerName) {
        this.readerName = readerName;
    }

    public String getFineReason() {
        return fineReason;
    }

    public void setFineReason(String fineReason) {
        this.fineReason = fineReason;
    }

    public String getFineAmount() {
        return fineAmount;
    }

    public void setFineAmount(String fineAmount) {
        this.fineAmount = fineAmount;
    }
}
