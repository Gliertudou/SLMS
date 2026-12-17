package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.ReaderDao;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 读者数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class ReaderDaoImpl implements ReaderDao {

    // 按手机号查询读者（登录 / 注册唯一性校验）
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

    // 按借阅卡号查询读者（登录）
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

    // 新增读者（注册时密码已 SHA-256 摘要），返回自增 reader_id
    @Override
    public int insert(Reader reader) {
        String sql = "INSERT INTO reader(card_no, phone, password, name, gender, email, college, credit_score, status) "
                + "VALUES(?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, reader.getCardNo());
            ps.setString(2, reader.getPhone());
            ps.setString(3, reader.getPassword());
            ps.setString(4, reader.getName());
            ps.setString(5, reader.getGender());
            ps.setString(6, reader.getEmail());
            ps.setString(7, reader.getCollege());
            ps.setInt(8, reader.getCreditScore());
            ps.setInt(9, reader.getStatus());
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

    // 注册后按自增 reader_id 回填正式借阅卡号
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

    // 登录成功更新最后登录时间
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

    // 后台读者组合查询：卡号 / 姓名 / 学院 LIKE 动态条件
    @Override
    public List<Reader> findByCondition(String cardNo, String name, String college) {
        StringBuilder sql = new StringBuilder("SELECT * FROM reader WHERE 1=1");
        List<String> params = new ArrayList<>();
        if (cardNo != null && !cardNo.trim().isEmpty()) {
            sql.append(" AND card_no LIKE ?");
            params.add("%" + cardNo.trim() + "%");
        }
        if (name != null && !name.trim().isEmpty()) {
            sql.append(" AND name LIKE ?");
            params.add("%" + name.trim() + "%");
        }
        if (college != null && !college.trim().isEmpty()) {
            sql.append(" AND college LIKE ?");
            params.add("%" + college.trim() + "%");
        }
        sql.append(" ORDER BY reader_id");

        List<Reader> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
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

    // 按 reader_id 查询读者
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

    // 修改读者个人资料（姓名 / 邮箱 / 学院）
    @Override
    public int updateProfile(int readerId, String name, String email, String college) {
        String sql = "UPDATE reader SET name = ?, email = ?, college = ? WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            if (email == null || email.isEmpty()) {
                ps.setNull(2, java.sql.Types.VARCHAR);
            } else {
                ps.setString(2, email);
            }
            if (college == null || college.isEmpty()) {
                ps.setNull(3, java.sql.Types.VARCHAR);
            } else {
                ps.setString(3, college);
            }
            ps.setInt(4, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 修改读者密码摘要
    @Override
    public int updatePassword(int readerId, String password) {
        String sql = "UPDATE reader SET password = ? WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, password);
            ps.setInt(2, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 修改读者状态（1 正常 / 0 停借 / 2 注销）
    @Override
    public int updateStatus(int readerId, int status) {
        String sql = "UPDATE reader SET status = ? WHERE reader_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, readerId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 统计读者未归还借阅数（status 1/3），注销前校验
    @Override
    public int countActiveBorrows(int readerId) {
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

    // 统计读者未缴罚金数（status=1），注销前校验
    @Override
    public int countUnpaidFines(int readerId) {
        String sql = "SELECT COUNT(*) FROM fine WHERE reader_id = ? AND status = 1";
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

    // 将 reader 表结果集映射为 Reader 实体
    private Reader mapRow(ResultSet rs) throws SQLException {
        Reader r = new Reader();
        r.setReaderId(rs.getInt("reader_id"));
        r.setCardNo(rs.getString("card_no"));
        r.setPhone(rs.getString("phone"));
        r.setPassword(rs.getString("password"));
        r.setName(rs.getString("name"));
        r.setGender(rs.getString("gender"));
        r.setEmail(rs.getString("email"));
        r.setCollege(rs.getString("college"));
        r.setCreditScore(rs.getInt("credit_score"));
        r.setStatus(rs.getInt("status"));
        r.setRegisterTime(rs.getTimestamp("register_time"));
        r.setLastLoginTime(rs.getTimestamp("last_login_time"));
        return r;
    }
}
