package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.BookService;
import com.gzlg.slms.service.impl.BookServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 读者端图书检索（组合条件 + 仅看可借 + 分页）
 * 访问路径：/reader/books  —— 受 LoginFilter（/reader/*）保护，未登录自动跳登录页
 */
@WebServlet("/reader/books")
public class BookSearchServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BookService bookService = new BookServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String title = trim(request.getParameter("title"));
        String author = trim(request.getParameter("author"));
        String category = trim(request.getParameter("category"));
        // 复选框只在勾选时提交，未提交即为 false
        boolean onlyAvailable = "1".equals(request.getParameter("onlyAvailable"));
        int pageNo = parseInt(request.getParameter("page"), 1);

        PageBean<Book> pageBean = bookService.search(title, author, category, onlyAvailable, pageNo);

        // 回显与分页链接所需数据
        request.setAttribute("pageBean", pageBean);
        request.setAttribute("categories", bookService.listCategories());
        request.setAttribute("title", title);
        request.setAttribute("author", author);
        request.setAttribute("category", category);
        request.setAttribute("onlyAvailable", Boolean.valueOf(onlyAvailable));

        request.getRequestDispatcher("/reader/bookList.jsp").forward(request, response);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        if (value == null || value.trim().length() == 0) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            // 手工改地址栏传非数字时，回落到第 1 页，不抛 500
            return defaultValue;
        }
    }
}
