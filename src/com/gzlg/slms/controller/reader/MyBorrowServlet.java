package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.BorrowItem;
import com.gzlg.slms.common.PageBean;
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
 * 我的借阅（仅当前登录读者的记录）
 * 访问路径：/reader/myborrows?page=N
 */
@WebServlet("/reader/myborrows")
public class MyBorrowServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BorrowService borrowService = new BorrowServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int pageNo = parseInt(request.getParameter("page"), 1);
        PageBean<BorrowItem> pageBean = borrowService.pageMyBorrows(reader.getReaderId(), pageNo);

        // 一次性提示（还书结果）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        request.setAttribute("pageBean", pageBean);
        request.setAttribute("quota", borrowService.quota(reader.getReaderId()));
        request.getRequestDispatcher("/reader/myBorrows.jsp").forward(request, response);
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
