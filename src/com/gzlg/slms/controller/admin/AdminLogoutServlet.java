package com.gzlg.slms.controller.admin;

import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 管理员退出（销毁 Session）
 */
@WebServlet("/admin/logout")
public class AdminLogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            Admin admin = (Admin) session.getAttribute("admin");
            if (admin != null) {
                // 先记录退出日志，再移除管理员登录态
                OperationLogUtil.log(request, "退出系统", "管理员 " + admin.getUsername() + " 退出后台");
            }
            session.removeAttribute("admin");
            // 若同时登录了读者则保留读者，否则销毁 Session
            if (session.getAttribute("reader") == null) {
                session.invalidate();
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        doGet(request, response);
    }
}
