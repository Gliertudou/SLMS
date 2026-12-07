package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 图书数据访问实现（JDBC + PreparedStatement 防注入）
 * 动态条件用 StringBuilder 拼 SQL 骨架，所有取值一律走占位符 ?，不做字符串拼接。
 */
public class BookDaoImpl implements BookDao {

    @Override
    public List<Book> search(String title, String author, String category,
                             boolean onlyAvailable, int offset, int limit) {
        List<Object> params = new ArrayList<Object>();
        String sql = "SELECT book_id, isbn, title, author, publisher, category, publish_date, "
                + "total_copies, borrowed_count, available_count, cover, status, create_time "
                + "FROM book"
                + buildWhere(title, author, category, onlyAvailable, params)
                + " ORDER BY book_id ASC LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);

        List<Book> books = new ArrayList<Book>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    books.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return books;
    }

    @Override
    public int countSearch(String title, String author, String category, boolean onlyAvailable) {
        List<Object> params = new ArrayList<Object>();
        String sql = "SELECT COUNT(*) FROM book"
                + buildWhere(title, author, category, onlyAvailable, params);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindParams(ps, params);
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
    public List<String> listCategories() {
        String sql = "SELECT DISTINCT category FROM book "
                + "WHERE status = 1 AND category IS NOT NULL AND category <> '' ORDER BY category";
        List<String> categories = new ArrayList<String>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                categories.add(rs.getString(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categories;
    }

    @Override
    public Book findById(int bookId) {
        String sql = "SELECT book_id, isbn, title, author, publisher, category, publish_date, "
                + "total_copies, borrowed_count, available_count, cover, status, create_time "
                + "FROM book WHERE book_id = ?";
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

    /**
     * 拼接公共 WHERE 子句（读者端固定只看上架图书），并把参数按顺序塞进 params
     */
    private String buildWhere(String title, String author, String category,
                              boolean onlyAvailable, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE status = 1");
        if (isNotBlank(title)) {
            where.append(" AND title LIKE ?");
            params.add(like(title));
        }
        if (isNotBlank(author)) {
            where.append(" AND author LIKE ?");
            params.add(like(author));
        }
        if (isNotBlank(category)) {
            where.append(" AND category LIKE ?");
            params.add(like(category));
        }
        if (onlyAvailable) {
            where.append(" AND available_count > 0");
        }
        return where.toString();
    }

    private void bindParams(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    /**
     * 模糊查询参数：转义 % _ \ ，避免用户输入通配符把全表搜出来
     */
    private String like(String keyword) {
        String escaped = keyword.trim()
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
        return "%" + escaped + "%";
    }

    private boolean isNotBlank(String s) {
        return s != null && s.trim().length() > 0;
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
