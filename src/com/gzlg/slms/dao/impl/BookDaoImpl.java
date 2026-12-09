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
 * 组员B：读者端检索；组员C：后台 CRUD/藏量
 */
public class BookDaoImpl implements BookDao {

    // ==================== 组员B：读者端检索 ====================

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
    public List<Book> recommend(List<String> categories, int excludeBookId, int limit) {
        List<Object> params = new ArrayList<Object>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT b.book_id, b.isbn, b.title, b.author, b.publisher, b.category, ")
           .append("b.publish_date, b.total_copies, b.borrowed_count, b.available_count, ")
           .append("b.cover, b.status, b.create_time ")
           .append("FROM book b ")
           .append("LEFT JOIN (SELECT book_id, COUNT(*) AS borrow_cnt FROM borrow_record GROUP BY book_id) br ")
           .append("  ON br.book_id = b.book_id ")
           .append("LEFT JOIN (SELECT book_id, AVG(rating) AS avg_rating FROM review GROUP BY book_id) rv ")
           .append("  ON rv.book_id = b.book_id ")
           .append("WHERE b.status = 1 ");
        if (categories != null && !categories.isEmpty()) {
            sql.append("AND b.category IN (");
            for (int i = 0; i < categories.size(); i++) {
                if (i > 0) {
                    sql.append(", ");
                }
                sql.append("?");
            }
            sql.append(") ");
            params.addAll(categories);
        }
        if (excludeBookId > 0) {
            sql.append("AND b.book_id <> ? ");
            params.add(excludeBookId);
        }
        // 加权排序：借阅次数权重 3 + 平均评分权重 2 + 可借数权重 1，热度高者优先
        sql.append("ORDER BY (COALESCE(br.borrow_cnt, 0) * 3 + COALESCE(rv.avg_rating, 0) * 2 + b.available_count) DESC, ")
           .append("b.book_id ASC LIMIT ?");
        params.add(limit);

        List<Book> books = new ArrayList<Book>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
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

    // ==================== 组员C：后台 CRUD/藏量 ====================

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
        List<Book> list = new ArrayList<Book>();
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

    // ==================== 共用 ====================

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

    /**
     * 拼接公共 WHERE 子句（读者端固定只看上架图书）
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
