package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.CounterDao;
import com.gzlg.slms.entity.BorrowRecord;
import com.gzlg.slms.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 借还柜台数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class CounterDaoImpl implements CounterDao {

    private static final String JOIN_SELECT =
            "SELECT br.borrow_id, br.reader_id, br.book_id, br.borrow_date, br.due_date, "
                    + "br.return_date, br.renew_count, br.status, "
                    + "b.title AS book_title, b.isbn AS isbn, r.name AS reader_name "
                    + "FROM borrow_record br "
                    + "JOIN book b ON br.book_id = b.book_id "
                    + "JOIN reader r ON br.reader_id = r.reader_id ";

    // 柜台查询：按 ISBN 查在借记录（status 1/3），关联 book 与 reader
    @Override
    public List<BorrowRecord> findActiveByIsbn(String isbn) {
        String sql = JOIN_SELECT + "WHERE b.isbn = ? AND br.status IN (1, 3) ORDER BY br.borrow_date";
        List<BorrowRecord> list = new ArrayList<BorrowRecord>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, isbn);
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

    // 按借阅 ID 查询记录（关联 book/reader），用于柜台还书/遗失处理
    @Override
    public BorrowRecord findById(int borrowId) {
        String sql = JOIN_SELECT + "WHERE br.borrow_id = ?";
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

    // 遗失赔偿事务：锁定记录、关闭借阅、核减总藏量与在借数、写入未缴罚金
    @Override
    public int reportLoss(int borrowId, BigDecimal amount, String reason) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 锁定并校验记录（必须为在借：1借出/3逾期未还）
            int bookId;
            int readerId;
            String selSql = "SELECT book_id, reader_id, status FROM borrow_record WHERE borrow_id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(selSql)) {
                ps.setInt(1, borrowId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next() || rs.getInt("status") == 2) {
                        conn.rollback();
                        return 0;
                    }
                    bookId = rs.getInt("book_id");
                    readerId = rs.getInt("reader_id");
                }
            }

            // 2. 关闭借阅记录（视为已处理，记录实际归还时间）
            String closeSql = "UPDATE borrow_record SET return_date = NOW(), status = 2 WHERE borrow_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(closeSql)) {
                ps.setInt(1, borrowId);
                ps.executeUpdate();
            }

            // 3. 核减库存：书已遗失，总藏量-1、在借数-1（可借数不变）
            String stockSql = "UPDATE book SET total_copies = total_copies - 1, borrowed_count = borrowed_count - 1 "
                    + "WHERE book_id = ? AND total_copies > 0 AND borrowed_count > 0";
            int updated;
            try (PreparedStatement ps = conn.prepareStatement(stockSql)) {
                ps.setInt(1, bookId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                conn.rollback();
                return 0;
            }

            // 4. 写入赔偿罚金（未缴）
            String fineSql = "INSERT INTO fine(reader_id, borrow_id, amount, status, reason, create_time) "
                    + "VALUES(?,?,?,1,?,NOW())";
            try (PreparedStatement ps = conn.prepareStatement(fineSql)) {
                ps.setInt(1, readerId);
                ps.setInt(2, borrowId);
                ps.setBigDecimal(3, amount);
                ps.setString(4, reason);
                ps.executeUpdate();
            }

            conn.commit();
            return 1;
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
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    // 将借阅关联查询结果映射为 BorrowRecord 实体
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
        r.setBookTitle(rs.getString("book_title"));
        r.setIsbn(rs.getString("isbn"));
        r.setReaderName(rs.getString("reader_name"));
        return r;
    }
}
