package com.gzlg.slms.entity;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * 罚金实体，对应表 fine
 * 含非表字段 readerName / bookTitle，仅用于关联查询结果展示
 */
public class Fine implements Serializable {
    private static final long serialVersionUID = 1L;

    private int fineId;          // 罚金ID
    private int readerId;        // 读者ID
    private Integer borrowId;    // 关联借阅记录(可空)
    private BigDecimal amount;   // 罚金金额
    private int status;          // 1未缴/2已缴
    private String reason;       // 原因
    private Date createTime;     // 产生时间
    private Date payTime;        // 缴纳时间

    // 非表字段：关联查询展示用
    private String readerName;   // 读者姓名
    private String bookTitle;    // 书名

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

    public Integer getBorrowId() {
        return borrowId;
    }

    public void setBorrowId(Integer borrowId) {
        this.borrowId = borrowId;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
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

    public Date getPayTime() {
        return payTime;
    }

    public void setPayTime(Date payTime) {
        this.payTime = payTime;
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
}
