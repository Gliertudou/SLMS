package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.CreditLogDao;
import com.gzlg.slms.entity.CreditLog;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 信用分流水数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class CreditLogDaoImpl implements CreditLogDao {

    // 查询读者信用分流水，按时间倒序（最新在前）
    @Override
    public List<CreditLog> findByReader(int readerId) {
        String sql = "SELECT * FROM credit_log WHERE reader_id = ? ORDER BY create_time DESC, log_id DESC";
        List<CreditLog> list = new ArrayList<CreditLog>();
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

    // 将 credit_log 表结果集映射为 CreditLog 实体
    private CreditLog mapRow(ResultSet rs) throws SQLException {
        CreditLog l = new CreditLog();
        l.setLogId(rs.getInt("log_id"));
        l.setReaderId(rs.getInt("reader_id"));
        l.setChangeValue(rs.getInt("change_value"));
        l.setCreditAfter(rs.getInt("credit_after"));
        l.setReason(rs.getString("reason"));
        l.setCreateTime(rs.getTimestamp("create_time"));
        return l;
    }
}
