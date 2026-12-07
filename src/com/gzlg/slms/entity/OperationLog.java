package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 操作日志实体，对应表 operation_log
 */
public class OperationLog implements Serializable {
    private static final long serialVersionUID = 1L;

    private int opId;            // 日志ID
    private Integer adminId;     // 管理员ID(可空，保留历史快照)
    private String adminName;    // 管理员用户名
    private String operation;    // 操作名称
    private String detail;       // 操作详情
    private String ip;           // IP地址
    private Date createTime;     // 操作时间

    public int getOpId() {
        return opId;
    }

    public void setOpId(int opId) {
        this.opId = opId;
    }

    public Integer getAdminId() {
        return adminId;
    }

    public void setAdminId(Integer adminId) {
        this.adminId = adminId;
    }

    public String getAdminName() {
        return adminName;
    }

    public void setAdminName(String adminName) {
        this.adminName = adminName;
    }

    public String getOperation() {
        return operation;
    }

    public void setOperation(String operation) {
        this.operation = operation;
    }

    public String getDetail() {
        return detail;
    }

    public void setDetail(String detail) {
        this.detail = detail;
    }

    public String getIp() {
        return ip;
    }

    public void setIp(String ip) {
        this.ip = ip;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }
}
