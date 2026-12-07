package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 图书评论实体，对应表 review（星级打分 + 评论内容）
 */
public class Review implements Serializable {
    private static final long serialVersionUID = 1L;

    private int reviewId;        // 评论ID
    private int bookId;          // 图书ID
    private int readerId;        // 读者ID
    private int rating;          // 评分(1-5星)
    private String content;      // 评论内容
    private Date createTime;     // 评论时间
    private String readerName;   // 评论人姓名（关联查询，非表字段）

    public int getReviewId() {
        return reviewId;
    }

    public void setReviewId(int reviewId) {
        this.reviewId = reviewId;
    }

    public int getBookId() {
        return bookId;
    }

    public void setBookId(int bookId) {
        this.bookId = bookId;
    }

    public int getReaderId() {
        return readerId;
    }

    public void setReaderId(int readerId) {
        this.readerId = readerId;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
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
