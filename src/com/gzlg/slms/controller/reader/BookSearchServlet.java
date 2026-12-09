package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BookService;
import com.gzlg.slms.service.RecommendService;
import com.gzlg.slms.service.impl.BookServiceImpl;
import com.gzlg.slms.service.impl.RecommendServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 读者端图书检索（组合条件 + 仅看可借 + 分页）
 * 访问路径：/reader/books  —— 受 LoginFilter（/reader/*）保护，未登录自动跳登录页
 */
@WebServlet("/reader/books")
public class BookSearchServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BookService bookService = new BookServiceImpl();

    private final RecommendService recommendService = new RecommendServiceImpl();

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

        // 个性化推荐：根据读者学院生成推荐书单（首次进入检索页即展示）
        loadRecommendations(request);

        request.getRequestDispatcher("/reader/bookList.jsp").forward(request, response);
    }

    /**
     * 从 Session 读取当前读者，按学院生成推荐书单放入 request。
     * 仅在无检索条件（首次进入）时展示，避免干扰主动搜索的结果阅读。
     */
    private void loadRecommendations(HttpServletRequest request) {
        boolean hasCondition = request.getParameter("title") != null
                || request.getParameter("author") != null
                || request.getParameter("category") != null;
        if (hasCondition) {
            return;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            return;
        }
        List<Book> recommends = recommendService.recommend(reader.getCollege(), 0);
        request.setAttribute("recommendCollege", reader.getCollege());
        request.setAttribute("recommendBooks", recommends);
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
