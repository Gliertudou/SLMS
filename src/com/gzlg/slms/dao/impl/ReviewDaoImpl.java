package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReviewDao;
import com.gzlg.slms.entity.Review;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 图书评论数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class ReviewDaoImpl implements ReviewDao {

    private static final String BASE_SELECT =
            "SELECT rv.review_id, rv.book_id, rv.reader_id, rv.rating, rv.content, rv.create_time, "
                    + "r.name AS reader_name "
                    + "FROM review rv JOIN reader r ON rv.reader_id = r.reader_id ";

    @Override
    public List<Review> findByBook(int bookId) {
        String sql = BASE_SELECT + "WHERE rv.book_id = ? ORDER BY rv.create_time DESC, rv.review_id DESC";
        List<Review> list = new ArrayList<Review>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public Review findByBookAndReader(int bookId, int readerId) {
        String sql = BASE_SELECT + "WHERE rv.book_id = ? AND rv.reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            ps.setInt(2, readerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public int insert(Review review) {
        String sql = "INSERT INTO review(book_id, reader_id, rating, content) VALUES(?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, review.getBookId());
            ps.setInt(2, review.getReaderId());
            ps.setInt(3, review.getRating());
            if (review.getContent() != null) {
                ps.setString(4, review.getContent());
            } else {
                ps.setNull(4, java.sql.Types.VARCHAR);
            }
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int update(Review review) {
        String sql = "UPDATE review SET rating = ?, content = ?, create_time = NOW() WHERE review_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, review.getRating());
            if (review.getContent() != null) {
                ps.setString(2, review.getContent());
            } else {
                ps.setNull(2, java.sql.Types.VARCHAR);
            }
            ps.setInt(3, review.getReviewId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public double avgRating(int bookId) {
        String sql = "SELECT COALESCE(AVG(rating), 0) FROM review WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int countByBook(int bookId) {
        String sql = "SELECT COUNT(*) FROM review WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Review mapRow(ResultSet rs) throws SQLException {
        Review rv = new Review();
        rv.setReviewId(rs.getInt("review_id"));
        rv.setBookId(rs.getInt("book_id"));
        rv.setReaderId(rs.getInt("reader_id"));
        rv.setRating(rs.getInt("rating"));
        rv.setContent(rs.getString("content"));
        rv.setCreateTime(rs.getTimestamp("create_time"));
        rv.setReaderName(rs.getString("reader_name"));
        return rv;
    }
}
