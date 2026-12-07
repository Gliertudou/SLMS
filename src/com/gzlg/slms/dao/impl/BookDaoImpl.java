package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 图书数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class BookDaoImpl implements BookDao {

    @Override
    public int insert(Book book) {
        String sql = "INSERT INTO book(isbn, title, author, publisher, category, publish_date, " +
                "total_copies, borrowed_count, available_count, cover, status) " +
                "VALUES(?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, book.getIsbn());
            ps.setString(2, book.getTitle());
            ps.setString(3, book.getAuthor());
            ps.setString(4, book.getPublisher());
            ps.setString(5, book.getCategory());
            if (book.getPublishDate() != null) {
                ps.setDate(6, new java.sql.Date(book.getPublishDate().getTime()));
            } else {
                ps.setNull(6, java.sql.Types.DATE);
            }
            ps.setInt(7, book.getTotalCopies());
            ps.setInt(8, book.getBorrowedCount());
            ps.setInt(9, book.getAvailableCount());
            ps.setString(10, book.getCover());
            ps.setInt(11, book.getStatus());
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
    public int update(Book book) {
        // 不更新 borrowed_count / status：在借数量由借还流程维护，状态由上下架操作维护
        String sql = "UPDATE book SET isbn=?, title=?, author=?, publisher=?, category=?, " +
                "publish_date=?, total_copies=?, available_count=?, cover=? WHERE book_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, book.getIsbn());
            ps.setString(2, book.getTitle());
            ps.setString(3, book.getAuthor());
            ps.setString(4, book.getPublisher());
            ps.setString(5, book.getCategory());
            if (book.getPublishDate() != null) {
                ps.setDate(6, new java.sql.Date(book.getPublishDate().getTime()));
            } else {
                ps.setNull(6, java.sql.Types.DATE);
            }
            ps.setInt(7, book.getTotalCopies());
            ps.setInt(8, book.getAvailableCount());
            ps.setString(9, book.getCover());
            ps.setInt(10, book.getBookId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int delete(int bookId) {
        String sql = "DELETE FROM book WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public int updateStatus(int bookId, int status) {
        String sql = "UPDATE book SET status = ? WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, bookId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public Book findById(int bookId) {
        String sql = "SELECT * FROM book WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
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
    public Book findByIsbn(String isbn) {
        String sql = "SELECT * FROM book WHERE isbn = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, isbn);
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
    public List<Book> findByKeyword(String keyword) {
        boolean has = keyword != null && !keyword.trim().isEmpty();
        String sql = has
                ? "SELECT * FROM book WHERE isbn LIKE ? OR title LIKE ? OR author LIKE ? ORDER BY book_id DESC"
                : "SELECT * FROM book ORDER BY book_id DESC";
        List<Book> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (has) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(1, like);
                ps.setString(2, like);
                ps.setString(3, like);
            }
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
    public int countActiveBorrows(int bookId) {
        String sql = "SELECT COUNT(*) FROM borrow_record WHERE book_id = ? AND status IN (1, 3)";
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

    @Override
    public int updateStock(int bookId, int totalCopies, int availableCount, int status) {
        String sql = "UPDATE book SET total_copies = ?, available_count = ?, status = ? WHERE book_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, totalCopies);
            ps.setInt(2, availableCount);
            ps.setInt(3, status);
            ps.setInt(4, bookId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Book mapRow(ResultSet rs) throws SQLException {
        Book b = new Book();
        b.setBookId(rs.getInt("book_id"));
        b.setIsbn(rs.getString("isbn"));
        b.setTitle(rs.getString("title"));
        b.setAuthor(rs.getString("author"));
        b.setPublisher(rs.getString("publisher"));
        b.setCategory(rs.getString("category"));
        b.setPublishDate(rs.getDate("publish_date"));
        b.setTotalCopies(rs.getInt("total_copies"));
        b.setBorrowedCount(rs.getInt("borrowed_count"));
        b.setAvailableCount(rs.getInt("available_count"));
        b.setCover(rs.getString("cover"));
        b.setStatus(rs.getInt("status"));
        b.setCreateTime(rs.getTimestamp("create_time"));
        return b;
    }
}
