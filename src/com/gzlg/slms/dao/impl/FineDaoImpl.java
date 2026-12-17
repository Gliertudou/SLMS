package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.FineDao;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 罚金数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class FineDaoImpl implements FineDao {

    private static final String BASE_SELECT =
            "SELECT f.fine_id, f.reader_id, f.borrow_id, f.amount, f.status, f.reason, f.create_time, f.pay_time, "
                    + "b.title AS book_title, r.name AS reader_name "
                    + "FROM fine f "
                    + "LEFT JOIN borrow_record br ON f.borrow_id = br.borrow_id "
                    + "LEFT JOIN book b ON br.book_id = b.book_id "
                    + "JOIN reader r ON f.reader_id = r.reader_id ";

    // 查询读者全部罚金（关联借阅/图书/读者取书名与姓名）
    @Override
    public List<Fine> findByReader(int readerId) {
        String sql = BASE_SELECT + "WHERE f.reader_id = ? ORDER BY f.create_time DESC, f.fine_id DESC";
        List<Fine> list = new ArrayList<Fine>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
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

    // 按 fine_id 查询罚金详情
    @Override
    public Fine findById(int fineId) {
        String sql = BASE_SELECT + "WHERE f.fine_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fineId);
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

    // 读者缴纳罚金：仅未缴(status=1)可缴，更新状态为已缴并写 pay_time
    @Override
    public int pay(int fineId, int readerId) {
        String sql = "UPDATE fine SET status = 2, pay_time = NOW() "
                + "WHERE fine_id = ? AND reader_id = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fineId);
            ps.setInt(2, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 后台按状态筛选罚金（status 为空查全部）
    @Override
    public List<Fine> findAll(Integer status) {
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        if (status != null) {
            sql.append("WHERE f.status = ? ");
        }
        sql.append("ORDER BY f.create_time DESC, f.fine_id DESC");
        List<Fine> list = new ArrayList<Fine>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (status != null) {
                ps.setInt(1, status);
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

    // 新增罚金记录，返回自增 fine_id
    @Override
    public int insert(Fine fine) {
        String sql = "INSERT INTO fine(reader_id, borrow_id, amount, status, reason) VALUES(?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, fine.getReaderId());
            if (fine.getBorrowId() != null) {
                ps.setInt(2, fine.getBorrowId());
            } else {
                ps.setNull(2, java.sql.Types.INTEGER);
            }
            ps.setBigDecimal(3, fine.getAmount());
            ps.setInt(4, fine.getStatus());
            ps.setString(5, fine.getReason());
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

    // 后台标记罚金已缴（status 1→2）
    @Override
    public int markPaid(int fineId) {
        String sql = "UPDATE fine SET status = 2, pay_time = NOW() WHERE fine_id = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fineId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 后台标记罚金已免除（status 1→3，申诉通过时调用）
    @Override
    public int markExempted(int fineId) {
        String sql = "UPDATE fine SET status = 3 WHERE fine_id = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fineId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 将 fine 关联查询结果映射为 Fine 实体
    private Fine mapRow(ResultSet rs) throws SQLException {
        Fine f = new Fine();
        f.setFineId(rs.getInt("fine_id"));
        f.setReaderId(rs.getInt("reader_id"));
        int borrowId = rs.getInt("borrow_id");
        f.setBorrowId(rs.wasNull() ? null : borrowId);
        f.setAmount(rs.getBigDecimal("amount"));
        f.setStatus(rs.getInt("status"));
        f.setReason(rs.getString("reason"));
        f.setCreateTime(rs.getTimestamp("create_time"));
        f.setPayTime(rs.getTimestamp("pay_time"));
        f.setBookTitle(rs.getString("book_title"));
        f.setReaderName(rs.getString("reader_name"));
        return f;
    }
}
