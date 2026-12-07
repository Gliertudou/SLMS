package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Review;

import java.util.List;

/**
 * 图书评论业务接口（星级打分 + 评论区）
 */
public interface ReviewService {

    /**
     * 提交/更新评论（一个读者对一本书仅一条，重复提交则更新）
     */
    Result submit(int bookId, int readerId, int rating, String content);

    /**
     * 查询某图书的全部评论
     */
    List<Review> listByBook(int bookId);

    /**
     * 某图书平均分
     */
    double avgRating(int bookId);

    /**
     * 某图书评论数
     */
    int countByBook(int bookId);
}
