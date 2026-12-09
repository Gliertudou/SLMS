package com.gzlg.slms.dao.impl;

import com.gzlg.slms.common.BorrowRule;
import com.gzlg.slms.dao.BorrowDao;
import com.gzlg.slms.entity.BorrowRecord;
import com.gzlg.slms.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 借阅数据访问实现（JDBC + PreparedStatement + 手动事务）
 */
public class BorrowDaoImpl implements BorrowDao {

    @Override
    public int countActiveByReader(int readerId) {
        String sql = "SELECT COUNT(*) FROM borrow_record WHERE reader_id = ? AND status IN (1, 3)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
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
    public boolean existsActiveSameIsbn(int readerId, String isbn) {
        String sql = "SELECT COUNT(*) FROM borrow_record br "
                + "JOIN book b ON br.book_id = b.book_id "
                + "WHERE br.reader_id = ? AND b.isbn = ? AND br.status IN (1, 3)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            ps.setString(2, isbn);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public int borrow(BorrowRecord record) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 扣库存：条件更新本身就是并发锁，扣不动说明已被借完/下架
            String updateSql = "UPDATE book SET borrowed_count = borrowed_count + 1, "
                    + "available_count = available_count - 1 "
                    + "WHERE book_id = ? AND status = 1 AND available_count > 0";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, record.getBookId());
                if (ps.executeUpdate() == 0) {
                    conn.rollback();
                    return 0;
                }
            }

            // 2. 插入借阅记录
            int borrowId = insertRecord(conn, record);
            if (borrowId == 0) {
                conn.rollback();
                return 0;
            }
            conn.commit();
            return borrowId;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignore) {
                    // 回滚失败无补救手段，忽略
                }
            }
            return 0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignore) {
                    // 连接即将关闭，忽略
                }
                try {
                    conn.close();
                } catch (SQLException ignore) {
                    // 关闭失败忽略
                }
            }
        }
    }

    @Override
    public int countByReader(int readerId) {
        String sql = "SELECT COUNT(*) FROM borrow_record WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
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
    public List<BorrowRecord> findByReader(int readerId, int offset, int limit) {
        // 未归还(status 1/3)排前，其余按借出时间倒序
        String sql = "SELECT br.borrow_id, br.reader_id, br.book_id, br.borrow_date, br.due_date, "
                + "br.return_date, br.renew_count, br.status, b.title, b.isbn "
                + "FROM borrow_record br JOIN book b ON br.book_id = b.book_id "
                + "WHERE br.reader_id = ? "
                + "ORDER BY CASE WHEN br.status IN (1, 3) THEN 0 ELSE 1 END, br.borrow_date DESC, br.borrow_id DESC "
                + "LIMIT ? OFFSET ?";
        List<BorrowRecord> list = new ArrayList<BorrowRecord>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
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
    public BorrowRecord findByIdAndReader(int borrowId, int readerId) {
        String sql = "SELECT br.borrow_id, br.reader_id, br.book_id, br.borrow_date, br.due_date, "
                + "br.return_date, br.renew_count, br.status, b.title, b.isbn "
                + "FROM borrow_record br JOIN book b ON br.book_id = b.book_id "
                + "WHERE br.borrow_id = ? AND br.reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, borrowId);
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
    public boolean existsActiveReservation(int bookId) {
        String sql = "SELECT COUNT(*) FROM reservation WHERE book_id = ? AND status IN (1, 2)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean renew(int borrowId, int readerId, Date newDueDate, int maxRenewCount) {
        String sql = "UPDATE borrow_record SET due_date = ?, renew_count = renew_count + 1 "
                + "WHERE borrow_id = ? AND reader_id = ? AND status = 1 AND renew_count < ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTimestamp(1, new Timestamp(newDueDate.getTime()));
            ps.setInt(2, borrowId);
            ps.setInt(3, readerId);
            ps.setInt(4, maxRenewCount);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public BorrowRecord findById(int borrowId) {
        String sql = "SELECT br.borrow_id, br.reader_id, br.book_id, br.borrow_date, br.due_date, "
                + "br.return_date, br.renew_count, br.status, b.title, b.isbn "
                + "FROM borrow_record br JOIN book b ON br.book_id = b.book_id "
                + "WHERE br.borrow_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, borrowId);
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
    public int findReservationId(int readerId, int bookId, int status) {
        String sql = "SELECT reservation_id FROM reservation "
                + "WHERE reader_id = ? AND book_id = ? AND status = ? "
                + "ORDER BY reserve_time ASC, reservation_id ASC LIMIT 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            ps.setInt(2, bookId);
            ps.setInt(3, status);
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
    public int borrowReserved(BorrowRecord record, int reservationId) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 占用预约：仅「已通知」状态可取书；条件更新即并发锁
            String useReservationSql = "UPDATE reservation SET status = 4 "
                    + "WHERE reservation_id = ? AND reader_id = ? AND book_id = ? AND status = 2";
            try (PreparedStatement ps = conn.prepareStatement(useReservationSql)) {
                ps.setInt(1, reservationId);
                ps.setInt(2, record.getReaderId());
                ps.setInt(3, record.getBookId());
                if (ps.executeUpdate() == 0) {
                    conn.rollback();
                    return 0;
                }
            }

            // 2. 在借数 +1（保留本不在可借数中，故 available_count 不变）
            String updateBookSql = "UPDATE book SET borrowed_count = borrowed_count + 1 WHERE book_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateBookSql)) {
                ps.setInt(1, record.getBookId());
                ps.executeUpdate();
            }

            // 3. 插入借阅记录
            int borrowId = insertRecord(conn, record);
            if (borrowId == 0) {
                conn.rollback();
                return 0;
            }
            conn.commit();
            return borrowId;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignore) {
                    // 回滚失败无补救手段，忽略
                }
            }
            return 0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignore) {
                    // 连接即将关闭，忽略
                }
                try {
                    conn.close();
                } catch (SQLException ignore) {
                    // 关闭失败忽略
                }
            }
        }
    }

    /**
     * 插入借阅记录（借书与预约取书共用，需在同一事务连接内调用）
     */
    private int insertRecord(Connection conn, BorrowRecord record) throws SQLException {
        String sql = "INSERT INTO borrow_record"
                + "(reader_id, book_id, borrow_date, due_date, return_date, renew_count, status) "
                + "VALUES(?, ?, ?, ?, NULL, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, record.getReaderId());
            ps.setInt(2, record.getBookId());
            ps.setTimestamp(3, new Timestamp(record.getBorrowDate().getTime()));
            ps.setTimestamp(4, new Timestamp(record.getDueDate().getTime()));
            ps.setInt(5, record.getRenewCount());
            ps.setInt(6, record.getStatus());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    @Override
    public boolean existsFine(int borrowId) {
        String sql = "SELECT COUNT(*) FROM fine WHERE borrow_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, borrowId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public int returnBook(BorrowRecord record, BigDecimal fineAmount, String fineReason) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 更新借阅记录：条件带 reader_id 与未还状态，防重复归还/越权归还
            String updateRecordSql = "UPDATE borrow_record SET return_date = ?, status = 2 "
                    + "WHERE borrow_id = ? AND reader_id = ? AND status IN (1, 3)";
            try (PreparedStatement ps = conn.prepareStatement(updateRecordSql)) {
                ps.setTimestamp(1, new Timestamp(record.getReturnDate().getTime()));
                ps.setInt(2, record.getBorrowId());
                ps.setInt(3, record.getReaderId());
                if (ps.executeUpdate() == 0) {
                    conn.rollback();
                    return RETURN_FAIL;
                }
            }

            // 2. 查该书队首等待预约（status=1 等待）
            int reservationId = 0;
            String waitingSql = "SELECT reservation_id FROM reservation "
                    + "WHERE book_id = ? AND status = 1 "
                    + "ORDER BY reserve_time ASC, reservation_id ASC LIMIT 1";
            try (PreparedStatement ps = conn.prepareStatement(waitingSql)) {
                ps.setInt(1, record.getBookId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        reservationId = rs.getInt(1);
                    }
                }
            }

            // 3. 回补库存：有预约则不增加可借数（这一本转为预约保留），仅减少在借数
            String updateBookSql = reservationId > 0
                    ? "UPDATE book SET borrowed_count = borrowed_count - 1 WHERE book_id = ?"
                    : "UPDATE book SET borrowed_count = borrowed_count - 1, "
                    + "available_count = available_count + 1 WHERE book_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateBookSql)) {
                ps.setInt(1, record.getBookId());
                ps.executeUpdate();
            }

            // 4. 通知队首预约读者：状态置为已通知并记录通知时间
            if (reservationId > 0) {
                String notifySql = "UPDATE reservation SET status = 2, notify_time = NOW() "
                        + "WHERE reservation_id = ? AND status = 1";
                try (PreparedStatement ps = conn.prepareStatement(notifySql)) {
                    ps.setInt(1, reservationId);
                    ps.executeUpdate();
                }
            }

            // 5. 逾期则生成罚金记录（status=1 未缴）
            if (fineAmount != null && fineAmount.compareTo(BigDecimal.ZERO) > 0) {
                String insertFineSql = "INSERT INTO fine(reader_id, borrow_id, amount, status, reason, create_time) "
                        + "VALUES(?, ?, ?, 1, ?, NOW())";
                try (PreparedStatement ps = conn.prepareStatement(insertFineSql)) {
                    ps.setInt(1, record.getReaderId());
                    ps.setInt(2, record.getBorrowId());
                    ps.setBigDecimal(3, fineAmount);
                    ps.setString(4, fineReason);
                    ps.executeUpdate();
                }
            }

            conn.commit();
            return reservationId;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignore) {
                    // 回滚失败无补救手段，忽略
                }
            }
            return RETURN_FAIL;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignore) {
                    // 连接即将关闭，忽略
                }
                try {
                    conn.close();
                } catch (SQLException ignore) {
                    // 关闭失败忽略
                }
            }
        }
    }

    @Override
    public int addBorrowCreditReward(int readerId, int bookId) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 统计读者当日已获借阅信用奖励（reason 以「借阅奖励」标记，按自然日）
            int todayReward = 0;
            String countSql = "SELECT COALESCE(SUM(change_value), 0) FROM credit_log "
                    + "WHERE reader_id = ? AND change_value > 0 AND reason LIKE '借阅奖励%' "
                    + "AND create_time >= CURDATE()";
            try (PreparedStatement ps = conn.prepareStatement(countSql)) {
                ps.setInt(1, readerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        todayReward = rs.getInt(1);
                    }
                }
            }

            // 2. 已达每日上限，不加分
            if (todayReward >= BorrowRule.DAILY_CREDIT_REWARD_MAX) {
                conn.rollback();
                return 0;
            }

            // 3. credit_score +1
            String updateScoreSql = "UPDATE reader SET credit_score = credit_score + 1 WHERE reader_id = ?";
            int updated;
            try (PreparedStatement ps = conn.prepareStatement(updateScoreSql)) {
                ps.setInt(1, readerId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                conn.rollback();
                return 0;
            }

            // 4. 写信用流水（reason 标记为「借阅奖励」，credit_after 取最新值）
            String insertLogSql = "INSERT INTO credit_log(reader_id, change_value, credit_after, reason, create_time) "
                    + "VALUES(?, ?, (SELECT credit_score FROM reader WHERE reader_id = ?), ?, NOW())";
            try (PreparedStatement ps = conn.prepareStatement(insertLogSql)) {
                ps.setInt(1, readerId);
                ps.setInt(2, BorrowRule.BORROW_CREDIT_REWARD);
                ps.setInt(3, readerId);
                ps.setString(4, "借阅奖励：图书 #" + bookId);
                ps.executeUpdate();
            }

            conn.commit();
            return BorrowRule.BORROW_CREDIT_REWARD;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignore) {
                    // 回滚失败无补救手段，忽略
                }
            }
            return 0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignore) {
                    // 连接即将关闭，忽略
                }
                try {
                    conn.close();
                } catch (SQLException ignore) {
                    // 关闭失败忽略
                }
            }
        }
    }

    private BorrowRecord mapRow(ResultSet rs) throws SQLException {
        BorrowRecord r = new BorrowRecord();
        r.setBorrowId(rs.getInt("borrow_id"));
        r.setReaderId(rs.getInt("reader_id"));
        r.setBookId(rs.getInt("book_id"));
        r.setBorrowDate(rs.getTimestamp("borrow_date"));
        r.setDueDate(rs.getTimestamp("due_date"));
        r.setReturnDate(rs.getTimestamp("return_date"));
        r.setRenewCount(rs.getInt("renew_count"));
        r.setStatus(rs.getInt("status"));
        // 关联查询字段
        r.setBookTitle(rs.getString("title"));
        r.setIsbn(rs.getString("isbn"));
        return r;
    }
}
