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

        Result result = readerService.login(account, password);
        if (result.isSuccess()) {
            // 登录成功：把读者对象放入 Session
            Reader reader = (Reader) result.getData();
            HttpSession session = request.getSession();
            session.setAttribute("reader", reader);
            response.sendRedirect(request.getContextPath() + "/reader/index.jsp");
        } else {
            request.setAttribute("msg", result.getMsg());
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
