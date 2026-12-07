package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReaderDao;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * 读者数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class ReaderDaoImpl implements ReaderDao {

    @Override
    public Reader findByPhone(String phone) {
        String sql = "SELECT * FROM reader WHERE phone = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, phone);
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
    public Reader findByCardNo(String cardNo) {
        String sql = "SELECT * FROM reader WHERE card_no = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cardNo);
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
    public int insert(Reader reader) {
        String sql = "INSERT INTO reader(card_no, phone, password, name, gender, email, credit_score, status) "
                + "VALUES(?,?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, reader.getCardNo());
            ps.setString(2, reader.getPhone());
            ps.setString(3, reader.getPassword());
            ps.setString(4, reader.getName());
            ps.setString(5, reader.getGender());
            ps.setString(6, reader.getEmail());
            ps.setInt(7, reader.getCreditScore());
            ps.setInt(8, reader.getStatus());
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
    public void updateCardNo(int readerId, String cardNo) {
        String sql = "UPDATE reader SET card_no = ? WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cardNo);
            ps.setInt(2, readerId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void updateLastLoginTime(int readerId) {
        String sql = "UPDATE reader SET last_login_time = NOW() WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, readerId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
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
