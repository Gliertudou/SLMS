package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Admin;

import java.util.List;

/**
 * 管理员数据访问接口
 */
public interface AdminDao {

    Admin findByUsername(String username);

    List<Admin> findAll();

    int insert(Admin admin);

    int delete(int adminId);

    int updateStatus(int adminId, int status);

    int updateRole(int adminId, int role);

    int updatePassword(int adminId, String password);
}
