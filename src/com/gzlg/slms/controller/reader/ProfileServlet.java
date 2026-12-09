package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.service.impl.ReaderServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 读者个人主页：查看与修改姓名、邮箱、密码
 * GET  /reader/profile           个人主页
 * POST /reader/profile           action=profile 修改姓名/邮箱；action=password 修改密码
 */
@WebServlet("/reader/profile")
public class ProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 取出一次性提示（PRG 模式，避免刷新重复提交）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        // 每次进入都从数据库取最新资料，避免 Session 数据过期
        Reader fresh = readerService.getById(reader.getReaderId());
        if (fresh != null) {
            session.setAttribute("reader", fresh);
        }
        request.setAttribute("profile", fresh != null ? fresh : reader);
        request.getRequestDispatcher("/reader/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        Result result;
        if ("password".equals(action)) {
            result = readerService.changePassword(
                    reader.getReaderId(),
                    request.getParameter("oldPassword"),
                    request.getParameter("newPassword"),
                    request.getParameter("confirmPassword"));
        } else {
            result = readerService.updateProfile(
                    reader.getReaderId(),
                    request.getParameter("name"),
                    request.getParameter("email"),
                    request.getParameter("college"));
            if (result.isSuccess()) {
                // 资料变更后同步 Session，顶部栏姓名即时更新
                session.setAttribute("reader", result.getData());
            }
        }

        session.setAttribute("flashMsg", result.getMsg());
        session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
        response.sendRedirect(request.getContextPath() + "/reader/profile");
    }
}
