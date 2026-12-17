package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.AdminDao;
import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 管理员数据访问实现（JDBC + PreparedStatement 防注入）
 */
public class AdminDaoImpl implements AdminDao {

    // 按用户名查询管理员（登录校验），username 字段唯一
    @Override
    public Admin findByUsername(String username) {
        String sql = "SELECT * FROM admin WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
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

    // 查询全部管理员，按 admin_id 升序
    @Override
    public List<Admin> findAll() {
        String sql = "SELECT * FROM admin ORDER BY admin_id";
        List<Admin> list = new ArrayList<>();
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

    // 新增管理员，返回自增 admin_id
    @Override
    public int insert(Admin admin) {
        String sql = "INSERT INTO admin(username, password, real_name, role, status) VALUES(?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, admin.getUsername());
            ps.setString(2, admin.getPassword());
            ps.setString(3, admin.getRealName());
            ps.setInt(4, admin.getRole());
            ps.setInt(5, admin.getStatus());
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

    // 按主键删除管理员
    @Override
    public int delete(int adminId) {
        String sql = "DELETE FROM admin WHERE admin_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, adminId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 修改管理员启用状态（1 启用 / 0 禁用）
    @Override
    public int updateStatus(int adminId, int status) {
        String sql = "UPDATE admin SET status = ? WHERE admin_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, adminId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 修改管理员角色（1 超级管理员 / 2 普通管理员）
    @Override
    public int updateRole(int adminId, int role) {
        String sql = "UPDATE admin SET role = ? WHERE admin_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, role);
            ps.setInt(2, adminId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 修改管理员密码摘要（SHA-256）
    @Override
    public int updatePassword(int adminId, String password) {
        String sql = "UPDATE admin SET password = ? WHERE admin_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, password);
            ps.setInt(2, adminId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 将 admin 表结果集映射为 Admin 实体
    private Admin mapRow(ResultSet rs) throws SQLException {
        Admin a = new Admin();
        a.setAdminId(rs.getInt("admin_id"));
        a.setUsername(rs.getString("username"));
        a.setPassword(rs.getString("password"));
        a.setRealName(rs.getString("real_name"));
        a.setRole(rs.getInt("role"));
        a.setStatus(rs.getInt("status"));
        a.setCreateTime(rs.getTimestamp("create_time"));
        return a;
    }
}
