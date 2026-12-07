package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Admin;

import java.util.List;

/**
 * 管理员业务接口
 */
public interface AdminService {

    Result login(String username, String password);

    List<Admin> listAll();

    Result add(Admin admin);

    Result delete(int adminId, int currentAdminId);

    Result updateStatus(int adminId, int status, int currentAdminId);

    Result updateRole(int adminId, int role, int currentAdminId);

    Result resetPassword(int adminId, String newPassword);
}
