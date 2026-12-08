package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 图书馆管理规则公告实体，对应表 notice
 */
public class Notice implements Serializable {
    private static final long serialVersionUID = 1L;

    private int noticeId;        // 公告ID
    private String title;        // 公告标题
    private String category;     // 公告分类
    private String summary;      // 摘要
    private String content;      // 正文
    private Date publishTime;    // 发布时间

    public int getNoticeId() {
        return noticeId;
    }

    public void setNoticeId(int noticeId) {
        this.noticeId = noticeId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getSummary() {
        return summary;
    }

    public void setSummary(String summary) {
        this.summary = summary;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Date getPublishTime() {
        return publishTime;
    }

    public void setPublishTime(Date publishTime) {
        this.publishTime = publishTime;
    }
}
