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

    // 统计读者当前未归还册数（status 1 借出 / 3 逾期未还），用于额度计算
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

    // 判断读者是否已借同一 ISBN 且未归还（借书前重复校验）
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

    // 借书事务：条件扣减库存（available_count > 0 防超借）+ 插入借阅记录，失败整体回滚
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

    // 统计读者历史借阅记录总数（分页用）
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

    // 分页查询读者借阅记录（关联 book 取书名/ISBN，未归还优先）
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

    // 按借阅 ID + 读者 ID 查询记录（校验记录归属）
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

    // 判断图书是否存在有效预约（status 1 等待 / 2 已通知），续借前校验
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

    // 续借：条件更新应还日期与续借次数（未归还且续借次数未达上限）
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

    // 按借阅 ID 查询记录（关联 book 取书名/ISBN）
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

    // 查询读者对某图书指定状态的最早一条预约记录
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

    // 预约取书事务：核销“已通知”预约 + 在借数 +1 + 插入借阅记录（保留本不占可借数）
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
    // 在指定事务连接内插入借阅记录，返回自增 borrow_id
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

    // 判断借阅记录是否已生成罚金（防重复生成）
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

    // 还书事务：更新记录为已还、处理预约保留/回补库存、生成逾期罚金并扣信用分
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
                // 6. 罚金生成扣信用分：每笔罚金扣 5 分（含冻结联动）
                deductFineCredit(conn, record.getReaderId(), record.getBorrowId());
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

    // 借阅信用奖励：每册 +1 分，按自然日统计已获奖励，每日上限 20 分
    @Override
    public int addBorrowCreditReward(int readerId, int bookId) {
        // 1. 统计读者当日已获借阅信用奖励（reason 以「借阅奖励」标记，按自然日）
        int todayReward = 0;
        String countSql = "SELECT COALESCE(SUM(change_value), 0) FROM credit_log "
                + "WHERE reader_id = ? AND change_value > 0 AND reason LIKE '借阅奖励%' "
                + "AND create_time >= CURDATE()";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(countSql)) {
            ps.setInt(1, readerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    todayReward = rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }

        // 2. 已达每日上限，不加分
        if (todayReward >= BorrowRule.DAILY_CREDIT_REWARD_MAX) {
            return 0;
        }

        // 3. 复用统一信用分变动（含冻结/解冻联动），失败不影响借书结果
        boolean ok = applyCreditChange(readerId, BorrowRule.BORROW_CREDIT_REWARD,
                "借阅奖励：图书 #" + bookId);
        return ok ? BorrowRule.BORROW_CREDIT_REWARD : 0;
    }

    // 统一信用分变动事务：更新 reader.credit_score、联动冻结/解冻并写 credit_log
    @Override
    public boolean applyCreditChange(int readerId, int change, String reason) {
        if (change == 0) {
            return true; // 无变动，直接成功
        }
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 更新信用分（条件带 status != 2，避免给已注销账号加减分）
            String updateScoreSql = "UPDATE reader SET credit_score = credit_score + ? "
                    + "WHERE reader_id = ? AND status != 2";
            int updated;
            try (PreparedStatement ps = conn.prepareStatement(updateScoreSql)) {
                ps.setInt(1, change);
                ps.setInt(2, readerId);
                updated = ps.executeUpdate();
            }
            if (updated == 0) {
                conn.rollback();
                return false;
            }

            // 2. 读取最新信用分与状态，判断冻结/解冻联动
            int creditAfter = 0;
            int status = 0;
            String selectSql = "SELECT credit_score, status FROM reader WHERE reader_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
                ps.setInt(1, readerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        creditAfter = rs.getInt("credit_score");
                        status = rs.getInt("status");
                    } else {
                        conn.rollback();
                        return false;
                    }
                }
            }

            // 3. 冻结/解冻联动（仅对未注销 status != 2 的账号生效）
            if (status != 2) {
                if (creditAfter < BorrowRule.FREEZE_THRESHOLD && status == 1) {
                    // 信用分过低，自动冻结
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE reader SET status = 0 WHERE reader_id = ? AND status = 1")) {
                        ps.setInt(1, readerId);
                        ps.executeUpdate();
                    }
                } else if (creditAfter >= BorrowRule.UNFREEZE_THRESHOLD && status == 0) {
                    // 信用分回到解冻门槛，自动解冻
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE reader SET status = 1 WHERE reader_id = ? AND status = 0")) {
                        ps.setInt(1, readerId);
                        ps.executeUpdate();
                    }
                }
            }

            // 4. 写信用流水
            String insertLogSql = "INSERT INTO credit_log(reader_id, change_value, credit_after, reason, create_time) "
                    + "VALUES(?, ?, ?, ?, NOW())";
            try (PreparedStatement ps = conn.prepareStatement(insertLogSql)) {
                ps.setInt(1, readerId);
                ps.setInt(2, change);
                ps.setInt(3, creditAfter);
                ps.setString(4, reason);
                ps.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignore) {
                    // 回滚失败无补救手段，忽略
                }
            }
            return false;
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
     * 罚金生成时扣信用分（在还书事务连接内执行，保证与还书/罚金写入同生共死）。
     * 每笔罚金扣 {@link BorrowRule#FINE_CREDIT_PENALTY} 分，并联动冻结（低于阈值）。
     */
    // 还书事务内扣罚金信用分（-5），低于阈值自动冻结并写 credit_log
    private void deductFineCredit(Connection conn, int readerId, int borrowId) throws SQLException {
        // 1. 扣信用分
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE reader SET credit_score = credit_score - ? WHERE reader_id = ? AND status != 2")) {
            ps.setInt(1, BorrowRule.FINE_CREDIT_PENALTY);
            ps.setInt(2, readerId);
            ps.executeUpdate();
        }

        // 2. 读取最新信用分与状态
        int creditAfter = 0;
        int status = 0;
        String selectSql = "SELECT credit_score, status FROM reader WHERE reader_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
            ps.setInt(1, readerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    creditAfter = rs.getInt("credit_score");
                    status = rs.getInt("status");
                }
            }
        }

        // 3. 信用分过低自动冻结
        if (creditAfter < BorrowRule.FREEZE_THRESHOLD && status == 1) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE reader SET status = 0 WHERE reader_id = ? AND status = 1")) {
                ps.setInt(1, readerId);
                ps.executeUpdate();
            }
        }

        // 4. 写信用流水
        String insertLogSql = "INSERT INTO credit_log(reader_id, change_value, credit_after, reason, create_time) "
                + "VALUES(?, ?, ?, ?, NOW())";
        try (PreparedStatement ps = conn.prepareStatement(insertLogSql)) {
            ps.setInt(1, readerId);
            ps.setInt(2, -BorrowRule.FINE_CREDIT_PENALTY);
            ps.setInt(3, creditAfter);
            ps.setString(4, "罚金扣分：借阅记录 #" + borrowId);
            ps.executeUpdate();
        }
    }

    // 将 borrow_record 关联查询结果映射为 BorrowRecord 实体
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
