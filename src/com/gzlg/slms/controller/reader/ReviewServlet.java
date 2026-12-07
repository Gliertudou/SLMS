package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReviewService;
import com.gzlg.slms.service.impl.ReviewServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 读者提交图书评论（星级打分 + 评论内容）
 * 访问路径：/reader/review（POST）
 */
@WebServlet("/reader/review")
public class ReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewService reviewService = new ReviewServiceImpl();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Reader reader = session == null ? null : (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int bookId = parseInt(request.getParameter("bookId"), 0);
        int rating = parseInt(request.getParameter("rating"), 0);
        String content = request.getParameter("content");

        Result result = reviewService.submit(bookId, reader.getReaderId(), rating, content);

        // PRG：一次性提示，避免刷新重复提交
        session.setAttribute("flashMsg", result.getMsg());
        session.setAttribute("flashOk", result.isSuccess());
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
