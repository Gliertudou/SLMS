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
 * 管理员登录
 */
@WebServlet("/admin/login")
public class AdminLoginServlet extends HttpServlet {

    private final AdminService adminService = new AdminServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        Result result = adminService.login(username, password);
        if (result.isSuccess()) {
            Admin admin = (Admin) result.getData();
            HttpSession session = request.getSession();
            session.setAttribute("admin", admin);
            // 记录登录日志
            OperationLogUtil.log(request, "登录系统", "管理员 " + admin.getUsername() + " 登录后台");
            response.sendRedirect(request.getContextPath() + "/admin/index.jsp");
        } else {
            request.setAttribute("msg", result.getMsg());
            request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
        }
    }
}
