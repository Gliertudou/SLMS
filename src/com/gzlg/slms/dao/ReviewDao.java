package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Review;

import java.util.List;

/**
 * 图书评论数据访问接口（星级打分 + 评论区）
 */
public interface ReviewDao {

    /**
     * 查询某图书的全部评论（关联读者姓名），按时间倒序
     */
    List<Review> findByBook(int bookId);

    /**
     * 查询某读者对某图书的已有评论（用于「一人一评」判断）
     */
    Review findByBookAndReader(int bookId, int readerId);

    /**
     * 新增评论
     *
     * @return 新增的评论ID（0 表示失败）
     */
    int insert(Review review);

    /**
     * 更新评论（评分与内容），并刷新评论时间
     *
     * @return 受影响行数（0 表示失败）
     */
    int update(Review review);

    /**
     * 某图书平均分（无评论返回 0）
     */
    double avgRating(int bookId);

    /**
     * 某图书评论数
     */
    int countByBook(int bookId);
}
