package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.BorrowQuota;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BookService;
import com.gzlg.slms.service.BorrowService;
import com.gzlg.slms.service.impl.BookServiceImpl;
import com.gzlg.slms.service.impl.BorrowServiceImpl;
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
 * 读者端图书详情
 * 访问路径：/reader/book?id=图书ID
 */
@WebServlet("/reader/book")
public class BookDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BookService bookService = new BookServiceImpl();
    private final BorrowService borrowService = new BorrowServiceImpl();
    private final ReviewService reviewService = new ReviewServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int bookId = parseInt(request.getParameter("id"), 0);
        Book book = bookService.findById(bookId);
        // 图书不存在或已逻辑删除（status=2），回到检索页
        if (book == null || book.getStatus() == 2) {
            // 图书不存在/参数非法，回到检索页
            response.sendRedirect(request.getContextPath() + "/reader/books");
            return;
        }

        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        BorrowQuota quota = reader == null ? null : borrowService.quota(reader.getReaderId());

        // 取出借阅操作的一次性提示（PRG 模式，避免刷新重复借书）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        request.setAttribute("book", book);
        request.setAttribute("quota", quota);
        request.setAttribute("reviewList", reviewService.listByBook(bookId));
        request.setAttribute("avgRating", reviewService.avgRating(bookId));
        request.setAttribute("reviewCount", reviewService.countByBook(bookId));
        request.getRequestDispatcher("/reader/bookDetail.jsp").forward(request, response);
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
