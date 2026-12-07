package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 读者实体，对应表 reader
 */
public class Reader implements Serializable {
    private static final long serialVersionUID = 1L;

    private int readerId;        // 读者ID
    private String cardNo;       // 借阅卡号（唯一）
    private String phone;        // 手机号（唯一）
    private String password;     // 密码(SHA-256哈希)
    private String name;         // 姓名
    private String gender;       // 性别
    private String email;        // 邮箱
    private String college;      // 学院
    private int creditScore;     // 信用分
    private int status;          // 1正常/0停借/2注销
    private Date registerTime;   // 注册时间
    private Date lastLoginTime;  // 最后登录时间

    public int getReaderId() {
        return readerId;
    }

    public void setReaderId(int readerId) {
        this.readerId = readerId;
    }

    public String getCardNo() {
        return cardNo;
    }

    public void setCardNo(String cardNo) {
        this.cardNo = cardNo;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getCollege() {
        return college;
    }

    public void setCollege(String college) {
        this.college = college;
    }

    public int getCreditScore() {
        return creditScore;
    }

    public void setCreditScore(int creditScore) {
        this.creditScore = creditScore;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getRegisterTime() {
        return registerTime;
    }

    public void setRegisterTime(Date registerTime) {
        this.registerTime = registerTime;
    }

    public Date getLastLoginTime() {
        return lastLoginTime;
    }

    public void setLastLoginTime(Date lastLoginTime) {
        this.lastLoginTime = lastLoginTime;
    }
}
