package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BorrowService;
import com.gzlg.slms.service.impl.BorrowServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 读者借书入口（只接受 POST，防止地址栏/刷新重复借书）
 * 访问路径：/reader/borrow  参数：bookId
 */
@WebServlet("/reader/borrow")
public class BorrowServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BorrowService borrowService = new BorrowServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/reader/books");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int bookId = parseInt(request.getParameter("bookId"), 0);
        Result result = borrowService.borrow(reader.getReaderId(), bookId);

        // PRG：结果放 Session 一次性提示，重定向回详情页
        session.setAttribute("flashMsg", result.getMsg());
        session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
        response.sendRedirect(request.getContextPath() + "/reader/book?id=" + bookId);
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.trim().length() == 0) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
