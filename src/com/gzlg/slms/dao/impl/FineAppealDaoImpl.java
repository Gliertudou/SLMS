package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.FineAppealDao;
import com.gzlg.slms.entity.FineAppeal;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 罚金申诉数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class FineAppealDaoImpl implements FineAppealDao {

    private static final String BASE_SELECT =
            "SELECT a.appeal_id, a.fine_id, a.reader_id, a.reason, a.status, a.handle_note, "
                    + "a.create_time, a.handle_time, r.name AS reader_name, f.reason AS fine_reason, "
                    + "f.amount AS fine_amount "
                    + "FROM fine_appeal a "
                    + "JOIN reader r ON a.reader_id = r.reader_id "
                    + "JOIN fine f ON a.fine_id = f.fine_id ";

    // 提交罚金申诉（status 0 待处理），返回自增 appeal_id
    @Override
    public int insert(FineAppeal appeal) {
        String sql = "INSERT INTO fine_appeal(fine_id, reader_id, reason, status) VALUES(?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, appeal.getFineId());
            ps.setInt(2, appeal.getReaderId());
            ps.setString(3, appeal.getReason());
            ps.setInt(4, appeal.getStatus());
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

    // 查询读者自己的申诉记录（关联读者、罚金取姓名/罚金金额）
    @Override
    public List<FineAppeal> findByReader(int readerId) {
        String sql = BASE_SELECT + "WHERE a.reader_id = ? ORDER BY a.create_time DESC, a.appeal_id DESC";
        List<FineAppeal> list = new ArrayList<FineAppeal>();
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

    // 按 appeal_id 查询申诉详情
    @Override
    public FineAppeal findById(int appealId) {
        String sql = BASE_SELECT + "WHERE a.appeal_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appealId);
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

    // 后台按状态筛选申诉（status 为空查全部，待处理优先）
    @Override
    public List<FineAppeal> findAll(Integer status) {
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        if (status != null) {
            sql.append("WHERE a.status = ? ");
        }
        sql.append("ORDER BY a.status ASC, a.create_time DESC, a.appeal_id DESC");
        List<FineAppeal> list = new ArrayList<FineAppeal>();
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

    // 管理员处理申诉：仅待处理(status=0)可处理，写入结果与处理时间
    @Override
    public int handle(int appealId, int status, String handleNote) {
        String sql = "UPDATE fine_appeal SET status = ?, handle_note = ?, handle_time = NOW() "
                + "WHERE appeal_id = ? AND status = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setString(2, handleNote);
            ps.setInt(3, appealId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 判断某读者对某罚金是否已有待处理申诉（防重复提交）
    @Override
    public boolean existsPending(int fineId, int readerId) {
        String sql = "SELECT COUNT(*) FROM fine_appeal WHERE fine_id = ? AND reader_id = ? AND status = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fineId);
            ps.setInt(2, readerId);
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

    // 将 fine_appeal 关联查询结果映射为 FineAppeal 实体
    private FineAppeal mapRow(ResultSet rs) throws SQLException {
        FineAppeal a = new FineAppeal();
        a.setAppealId(rs.getInt("appeal_id"));
        a.setFineId(rs.getInt("fine_id"));
        a.setReaderId(rs.getInt("reader_id"));
        a.setReason(rs.getString("reason"));
        a.setStatus(rs.getInt("status"));
        a.setHandleNote(rs.getString("handle_note"));
        a.setCreateTime(rs.getTimestamp("create_time"));
        a.setHandleTime(rs.getTimestamp("handle_time"));
        a.setReaderName(rs.getString("reader_name"));
        a.setFineReason(rs.getString("fine_reason"));
        a.setFineAmount(rs.getBigDecimal("fine_amount") == null ? "" : rs.getBigDecimal("fine_amount").toPlainString());
        return a;
    }
}
