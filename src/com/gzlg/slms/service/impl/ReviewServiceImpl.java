package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.ReviewDao;
import com.gzlg.slms.dao.impl.ReviewDaoImpl;
import com.gzlg.slms.entity.Review;
import com.gzlg.slms.service.ReviewService;

import java.util.List;

/**
 * 图书评论业务实现
 */
public class ReviewServiceImpl implements ReviewService {

    private final ReviewDao reviewDao = new ReviewDaoImpl();

    @Override
    public Result submit(int bookId, int readerId, int rating, String content) {
        if (bookId <= 0 || readerId <= 0) {
            return Result.fail("参数错误");
        }
        if (rating < 1 || rating > 5) {
            return Result.fail("评分须为1-5星");
        }
        String c = content == null ? "" : content.trim();
        if (c.length() > 500) {
            return Result.fail("评论内容不能超过500字");
        }

        Review r = new Review();
        r.setBookId(bookId);
        r.setReaderId(readerId);
        r.setRating(rating);
        r.setContent(c.isEmpty() ? null : c);

        Review existing = reviewDao.findByBookAndReader(bookId, readerId);
        if (existing == null) {
            if (reviewDao.insert(r) <= 0) {
                return Result.fail("评价失败，请重试");
            }
        } else {
            r.setReviewId(existing.getReviewId());
            if (reviewDao.update(r) <= 0) {
                return Result.fail("评价失败，请重试");
            }
        }
        return Result.ok();
    }

    @Override
    public List<Review> listByBook(int bookId) {
        return reviewDao.findByBook(bookId);
    }

    @Override
    public double avgRating(int bookId) {
        return reviewDao.avgRating(bookId);
    }

    @Override
    public int countByBook(int bookId) {
        return reviewDao.countByBook(bookId);
    }
}
