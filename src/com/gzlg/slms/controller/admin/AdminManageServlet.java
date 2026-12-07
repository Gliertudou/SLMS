package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.service.AdminService;
import com.gzlg.slms.service.impl.AdminServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 管理员账号管理（仅超级管理员可访问）
 * action: list / add / delete / updateStatus / updateRole / resetPassword
 */
@WebServlet("/admin/adminManage")
public class AdminManageServlet extends HttpServlet {

    private final AdminService adminService = new AdminServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Admin current = getCurrentAdmin(request);
        if (!checkSuperAdmin(request, response, current)) {
            return;
        }
        // 读取一次性提示消息
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("adminMsg");
        if (msg != null) {
            request.setAttribute("msg", msg);
            session.removeAttribute("adminMsg");
        }
        request.setAttribute("adminList", adminService.listAll());
        request.getRequestDispatcher("/admin/adminManage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Admin current = getCurrentAdmin(request);
        if (!checkSuperAdmin(request, response, current)) {
            return;
        }

        String action = request.getParameter("action");
        Result result = null;
        String logOp = null;
        String logDetail = null;

        if ("add".equals(action)) {
            String username = request.getParameter("username");
            String realName = request.getParameter("realName");
            String password = request.getParameter("password");
            int role = parseInt(request.getParameter("role"), 2);
            if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
                result = Result.fail("用户名和密码不能为空");
            } else {
                Admin admin = new Admin();
                admin.setUsername(username.trim());
                admin.setRealName(realName == null ? null : realName.trim());
                admin.setPassword(password);
                admin.setRole(role);
                result = adminService.add(admin);
                if (result.isSuccess()) {
                    logOp = "新增管理员";
                    logDetail = "新增管理员 " + admin.getUsername();
                }
            }
        } else if ("delete".equals(action)) {
            int adminId = parseInt(request.getParameter("adminId"), 0);
            result = adminService.delete(adminId, current.getAdminId());
            if (result.isSuccess()) {
                logOp = "删除管理员";
                logDetail = "删除管理员 id=" + adminId;
            }
        } else if ("updateStatus".equals(action)) {
            int adminId = parseInt(request.getParameter("adminId"), 0);
            int status = parseInt(request.getParameter("status"), 1);
            result = adminService.updateStatus(adminId, status, current.getAdminId());
            if (result.isSuccess()) {
                logOp = "修改管理员状态";
                logDetail = "修改管理员 id=" + adminId + " 状态为 " + (status == 1 ? "启用" : "禁用");
            }
        } else if ("updateRole".equals(action)) {
            int adminId = parseInt(request.getParameter("adminId"), 0);
            int role = parseInt(request.getParameter("role"), 2);
            result = adminService.updateRole(adminId, role, current.getAdminId());
            if (result.isSuccess()) {
                logOp = "修改管理员角色";
                logDetail = "修改管理员 id=" + adminId + " 角色为 " + (role == 1 ? "超级管理员" : "普通管理员");
            }
        } else if ("resetPassword".equals(action)) {
            int adminId = parseInt(request.getParameter("adminId"), 0);
            String newPassword = request.getParameter("newPassword");
            result = adminService.resetPassword(adminId, newPassword);
            if (result.isSuccess()) {
                logOp = "重置管理员密码";
                logDetail = "重置管理员 id=" + adminId + " 的密码";
            }
        } else {
            result = Result.fail("未知操作");
        }

        // 记录写操作日志
        if (result != null && result.isSuccess() && logOp != null) {
            OperationLogUtil.log(request, logOp, logDetail);
        }
        redirectWithMsg(request, response, result != null ? result.getMsg() : "操作失败");
    }

    private Admin getCurrentAdmin(HttpServletRequest request) {
        return (Admin) request.getSession().getAttribute("admin");
    }

    private boolean checkSuperAdmin(HttpServletRequest request, HttpServletResponse response, Admin current)
            throws ServletException, IOException {
        if (current == null || current.getRole() != 1) {
            request.setAttribute("msg", "只有超级管理员才能管理账号");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return false;
        }
        return true;
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }

    private void redirectWithMsg(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        request.getSession().setAttribute("adminMsg", msg == null ? "操作失败" : msg);
        response.sendRedirect(request.getContextPath() + "/admin/adminManage");
    }
}
