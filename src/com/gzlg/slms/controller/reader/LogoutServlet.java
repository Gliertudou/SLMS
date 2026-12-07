package com.gzlg.slms.controller.reader;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 读者退出（销毁 Session）
 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            // 只移除读者登录态；若同时登录了管理员则保留管理员，否则销毁 Session
            session.removeAttribute("reader");
            if (session.getAttribute("admin") == null) {
                session.invalidate();
            }
        }
        response.sendRedirect(request.getContextPath() + "/#features");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        doGet(request, response);
    }
}
