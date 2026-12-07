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
 * 读者还书（只接受 POST）
 * 访问路径：/reader/return  参数：borrowId
 */
@WebServlet("/reader/return")
public class ReturnServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BorrowService borrowService = new BorrowServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/reader/myborrows");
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

        int borrowId = parseInt(request.getParameter("borrowId"), 0);
        Result result = borrowService.returnBook(reader.getReaderId(), borrowId);

        session.setAttribute("flashMsg", result.getMsg());
        session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
        response.sendRedirect(request.getContextPath() + "/reader/myborrows");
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
