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
 * 读者登录
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String account = request.getParameter("account");
        String password = request.getParameter("password");
        String inputCode = request.getParameter("code");

        // 校验图形验证码（一次性：无论对错，读取后立即失效）
        // 内置测试账户 test 免验证码，便于快速体验
        HttpSession session = request.getSession();
        String realCode = (String) session.getAttribute("captcha");
        session.removeAttribute("captcha");

        boolean testAccount = "test".equals(account == null ? null : account.trim());
        if (!testAccount) {
            if (realCode == null || inputCode == null || inputCode.trim().isEmpty()) {
                request.setAttribute("msg", "请输入验证码");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }
            if (!realCode.equalsIgnoreCase(inputCode.trim())) {
                request.setAttribute("msg", "验证码错误，请重新输入");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }
        }

        Result result = readerService.login(account, password);
        if (result.isSuccess()) {
            // 登录成功：把读者对象放入 Session
            Reader reader = (Reader) result.getData();
            session.setAttribute("reader", reader);
            response.sendRedirect(request.getContextPath() + "/reader/home");
        } else {
            request.setAttribute("msg", result.getMsg());
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
