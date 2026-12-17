package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.OperationLogDao;
import com.gzlg.slms.entity.OperationLog;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 操作日志数据访问实现
 */
public class OperationLogDaoImpl implements OperationLogDao {

    // 写入后台操作日志（admin_id 可为空，保留操作人快照）
    @Override
    public int insert(OperationLog log) {
        String sql = "INSERT INTO operation_log(admin_id, admin_name, operation, detail, ip) VALUES(?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (log.getAdminId() != null) {
                ps.setInt(1, log.getAdminId());
            } else {
                ps.setNull(1, java.sql.Types.INTEGER);
            }
            ps.setString(2, log.getAdminName());
            ps.setString(3, log.getOperation());
            ps.setString(4, log.getDetail());
            ps.setString(5, log.getIp());
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 查询全部操作日志，按时间倒序
    @Override
    public List<OperationLog> findAll() {
        String sql = "SELECT * FROM operation_log ORDER BY create_time DESC, op_id DESC";
        List<OperationLog> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 统计操作日志总数（分页用）
    @Override
    public int count() {
        String sql = "SELECT COUNT(*) FROM operation_log";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 分页查询操作日志（LIMIT/OFFSET）
    @Override
    public List<OperationLog> findPage(int offset, int limit) {
        String sql = "SELECT * FROM operation_log ORDER BY create_time DESC, op_id DESC LIMIT ? OFFSET ?";
        List<OperationLog> list = new ArrayList<OperationLog>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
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

    // 将 operation_log 结果集映射为 OperationLog 实体
    private OperationLog mapRow(ResultSet rs) throws SQLException {
        OperationLog l = new OperationLog();
        l.setOpId(rs.getInt("op_id"));
        l.setAdminId(rs.getObject("admin_id") == null ? null : rs.getInt("admin_id"));
        l.setAdminName(rs.getString("admin_name"));
        l.setOperation(rs.getString("operation"));
        l.setDetail(rs.getString("detail"));
        l.setIp(rs.getString("ip"));
        l.setCreateTime(rs.getTimestamp("create_time"));
        return l;
    }
}
