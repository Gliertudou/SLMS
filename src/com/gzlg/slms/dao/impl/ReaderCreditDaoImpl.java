package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReaderCreditDao;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * 读者信用信息读取实现
 */
public class ReaderCreditDaoImpl implements ReaderCreditDao {

    @Override
    public Reader findById(int readerId) {
        String sql = "SELECT * FROM reader WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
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

    private Reader mapRow(ResultSet rs) throws SQLException {
        Reader r = new Reader();
        r.setReaderId(rs.getInt("reader_id"));
        r.setCardNo(rs.getString("card_no"));
        r.setPhone(rs.getString("phone"));
        r.setPassword(rs.getString("password"));
        r.setName(rs.getString("name"));
        r.setGender(rs.getString("gender"));
        r.setEmail(rs.getString("email"));
        r.setCreditScore(rs.getInt("credit_score"));
        r.setStatus(rs.getInt("status"));
        r.setRegisterTime(rs.getTimestamp("register_time"));
        r.setLastLoginTime(rs.getTimestamp("last_login_time"));
        return r;
    }
}
