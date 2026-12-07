package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.AdminDao;
import com.gzlg.slms.dao.impl.AdminDaoImpl;
import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.service.AdminService;
import com.gzlg.slms.util.PasswordUtil;

import java.util.List;

/**
 * 管理员业务实现
 */
public class AdminServiceImpl implements AdminService {

    private final AdminDao adminDao = new AdminDaoImpl();

    @Override
    public Result login(String username, String password) {
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            return Result.fail("请输入用户名和密码");
        }
        // 内置测试账户：不走数据库，方便测试
        if ("test".equals(username.trim()) && "test123".equals(password)) {
            return Result.ok(buildTestAdmin());
        }
        Admin admin = adminDao.findByUsername(username.trim());
        if (admin == null) {
            return Result.fail("账号不存在");
        }
        if (!PasswordUtil.sha256(password).equals(admin.getPassword())) {
            return Result.fail("密码错误");
        }
        if (admin.getStatus() == 0) {
            return Result.fail("该账号已被禁用");
        }
        return Result.ok(admin);
    }

    /**
     * 内置测试管理员（不走数据库，方便测试）
     */
    private Admin buildTestAdmin() {
        Admin a = new Admin();
        a.setAdminId(0);
        a.setUsername("test");
        a.setRealName("测试管理员");
        a.setRole(1);
        a.setStatus(1);
        return a;
    }

    @Override
    public List<Admin> listAll() {
        return adminDao.findAll();
    }

    @Override
    public Result add(Admin admin) {
        if (adminDao.findByUsername(admin.getUsername()) != null) {
            return Result.fail("用户名已存在");
        }
        if (!PasswordUtil.isValid(admin.getPassword())) {
            return Result.fail("密码须为6-16位且同时包含字母和数字");
        }
        admin.setPassword(PasswordUtil.sha256(admin.getPassword()));
        admin.setStatus(1);
        int id = adminDao.insert(admin);
        if (id <= 0) {
            return Result.fail("新增失败");
        }
        admin.setAdminId(id);
        return Result.ok(admin);
    }

    @Override
    public Result delete(int adminId, int currentAdminId) {
        if (adminId == currentAdminId) {
            return Result.fail("不能删除当前登录账号");
        }
        if (adminDao.delete(adminId) <= 0) {
            return Result.fail("删除失败");
        }
        return Result.ok();
    }

    @Override
    public Result updateStatus(int adminId, int status, int currentAdminId) {
        if (adminId == currentAdminId) {
            return Result.fail("不能修改自己的状态");
        }
        if (adminDao.updateStatus(adminId, status) <= 0) {
            return Result.fail("更新失败");
        }
        return Result.ok();
    }

    @Override
    public Result updateRole(int adminId, int role, int currentAdminId) {
        if (adminId == currentAdminId) {
            return Result.fail("不能修改自己的角色");
        }
        if (adminDao.updateRole(adminId, role) <= 0) {
            return Result.fail("更新失败");
        }
        return Result.ok();
    }

    @Override
    public Result resetPassword(int adminId, String newPassword) {
        if (!PasswordUtil.isValid(newPassword)) {
            return Result.fail("密码须为6-16位且同时包含字母和数字");
        }
        if (adminDao.updatePassword(adminId, PasswordUtil.sha256(newPassword)) <= 0) {
            return Result.fail("重置密码失败");
        }
        return Result.ok();
    }
}
