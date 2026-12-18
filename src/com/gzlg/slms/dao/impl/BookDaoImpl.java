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

    // 读者端图书组合检索：仅上架，按书名/作者/分类模糊匹配，可选仅看可借，LIMIT/OFFSET 分页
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

    // 统计符合条件的图书总数（与 search 共用 WHERE，用于分页）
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

    // 查询在架图书的去重分类列表（检索页分类下拉框）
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

    // 推荐图书：按“借阅热度×3 + 平均评分×2 + 可借数”加权排序（LEFT JOIN 借阅/评论聚合）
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

    // 新增图书，返回自增 book_id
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

    // 修改图书基本信息（不更新 borrowed_count 与 status，分别由借还流程/上下架维护）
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

    // 按主键物理删除图书（仅用于无任何关联记录的新书，调用前由 Service 校验）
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

    // 统计图书关联记录数：borrow_record / reservation / review 均以 book_id 外键引用 book
    @Override
    public int countReferences(int bookId) {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM borrow_record WHERE book_id = ?) + "
                + "(SELECT COUNT(*) FROM reservation WHERE book_id = ?) + "
                + "(SELECT COUNT(*) FROM review WHERE book_id = ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            ps.setInt(2, bookId);
            ps.setInt(3, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    // 逻辑删除图书：status=2（已删除）；同事务取消该书待处理的预约（等待/已通知 → 已取消），
    // 避免外键约束导致删除失败，同时保留借阅记录、罚金、评论等历史数据
    @Override
    public int logicalDelete(int bookId) {
        String cancelRsvSql = "UPDATE reservation SET status = 3 WHERE book_id = ? AND status IN (1, 2)";
        String deleteBookSql = "UPDATE book SET status = 2 WHERE book_id = ? AND status <> 2";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            int affected;
            try (PreparedStatement ps1 = conn.prepareStatement(cancelRsvSql);
                 PreparedStatement ps2 = conn.prepareStatement(deleteBookSql)) {
                ps1.setInt(1, bookId);
                ps1.executeUpdate();
                ps2.setInt(1, bookId);
                affected = ps2.executeUpdate();
            }
            conn.commit();
            return affected;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return 0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    // 图书上架 / 下架：status 1 上架、0 下架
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

    // 按 ISBN 查询图书（唯一索引），用于新增/编辑时的重复校验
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

    // 后台图书关键字检索：ISBN / 书名 / 作者模糊匹配，无关键字时查全部
    @Override
    public List<Book> findByKeyword(String keyword) {
        boolean has = keyword != null && !keyword.trim().isEmpty();
        // 排除逻辑删除（status=2）的图书，已删除图书不再出现在后台列表
        String sql = has
                ? "SELECT * FROM book WHERE status <> 2 AND (isbn LIKE ? OR title LIKE ? OR author LIKE ?) ORDER BY book_id DESC"
                : "SELECT * FROM book WHERE status <> 2 ORDER BY book_id DESC";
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

    // 统计图书未归还借阅数（status 1 借出 / 3 逾期未还），删除前校验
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

    // 调整藏量与上下架状态（增加藏量 / 遗失 / 损坏时由 Service 计算后写入）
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

    // 按主键查询图书（详情页、借书校验、后台编辑回填）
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
    // 动态拼接检索 WHERE 子句（固定 status=1 仅上架），参数放入 params 占位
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

    // 按顺序绑定动态 SQL 参数，防止 SQL 注入
    private void bindParams(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
    }

    /**
     * 模糊查询参数：转义 % _ \ ，避免用户输入通配符把全表搜出来
     */
    // 构造 LIKE 参数：转义 % _ \ 通配符，避免用户输入扩大匹配范围
    private String like(String keyword) {
        String escaped = keyword.trim()
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
        return "%" + escaped + "%";
    }

    // 判断字符串是否为非空白
    private boolean isNotBlank(String s) {
        return s != null && s.trim().length() > 0;
    }

    // 将 book 表结果集映射为 Book 实体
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
