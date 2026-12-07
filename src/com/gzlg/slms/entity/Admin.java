package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 管理员实体，对应表 admin
 */
public class Admin implements Serializable {
    private static final long serialVersionUID = 1L;

    private int adminId;        // 管理员ID
    private String username;    // 登录名（唯一）
    private String password;    // 密码(SHA-256哈希)
    private String realName;    // 姓名
    private int role;           // 1超级管理员/2普通管理员
    private int status;         // 1启用/0禁用
    private Date createTime;    // 创建时间

    public int getAdminId() {
        return adminId;
    }

    public void setAdminId(int adminId) {
        this.adminId = adminId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public int getRole() {
        return role;
    }

    public void setRole(int role) {
        this.role = role;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }
}
