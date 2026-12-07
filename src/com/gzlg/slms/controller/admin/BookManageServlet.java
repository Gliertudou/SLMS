package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.BookService;
import com.gzlg.slms.service.impl.BookServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.Date;
import java.util.List;
import java.util.UUID;

/**
 * 图书管理：新增、修改、上架/下架、删除、封面上传、藏量/遗失/损坏
 * action: add / update / offShelf / onShelf / delete
 *         / increaseStock / reportLoss / reportDamage
 */
@WebServlet("/admin/bookManage")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB 内存阈值
        maxFileSize = 2 * 1024 * 1024,        // 单文件最大 2MB
        maxRequestSize = 4 * 1024 * 1024)     // 整个请求最大 4MB
public class BookManageServlet extends HttpServlet {

    private final BookService bookService = new BookServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 读取一次性提示消息
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("bookMsg");
        if (msg != null) {
            request.setAttribute("msg", msg);
            session.removeAttribute("bookMsg");
        }

        // 编辑模式：按 bookId 回填表单
        int bookId = parseInt(request.getParameter("bookId"), 0);
        if (bookId > 0) {
            Book book = bookService.findById(bookId);
            if (book != null) {
                request.setAttribute("book", book);
            }
        }

        String keyword = request.getParameter("keyword");
        List<Book> bookList = bookService.list(keyword);
        request.setAttribute("bookList", bookList);
        request.setAttribute("keyword", keyword == null ? "" : keyword);
        request.getRequestDispatcher("/admin/bookManage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        Result result;
        String logOp = null;
        String logDetail = null;

        if ("add".equals(action) || "update".equals(action)) {
            boolean isAdd = "add".equals(action);
            Book book = new Book();
            if (!isAdd) {
                book.setBookId(parseInt(request.getParameter("bookId"), 0));
            }
            book.setIsbn(request.getParameter("isbn"));
            book.setTitle(request.getParameter("title"));
            book.setAuthor(request.getParameter("author"));
            book.setPublisher(request.getParameter("publisher"));
            book.setCategory(request.getParameter("category"));
            book.setPublishDate(parseDate(request.getParameter("publishDate")));
            book.setTotalCopies(parseInt(request.getParameter("totalCopies"), 0));

            try {
                Part coverPart = request.getPart("cover");
                String coverPath = handleCover(coverPart);
                if (coverPath != null) {
                    book.setCover(coverPath);
                }
                if (isAdd) {
                    result = bookService.add(book);
                    if (result.isSuccess()) {
                        logOp = "新增图书";
                        logDetail = "新增图书《" + book.getTitle() + "》ISBN=" + book.getIsbn();
                    }
                } else {
                    result = bookService.update(book);
                    if (result.isSuccess()) {
                        logOp = "修改图书";
                        logDetail = "修改图书《" + book.getTitle() + "》ISBN=" + book.getIsbn();
                    }
                }
            } catch (IllegalArgumentException e) {
                result = Result.fail(e.getMessage());
            } catch (Exception e) {
                e.printStackTrace();
                result = Result.fail("封面上传失败");
            }
        } else if ("delete".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            Book old = bookService.findById(bookId);
            result = bookService.delete(bookId);
            if (result.isSuccess()) {
                logOp = "删除图书";
                logDetail = old == null ? "删除图书 id=" + bookId
                        : "删除图书《" + old.getTitle() + "》ISBN=" + old.getIsbn();
            }
        } else if ("offShelf".equals(action) || "onShelf".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            int status = "offShelf".equals(action) ? 0 : 1;
            Book old = bookService.findById(bookId);
            result = bookService.updateStatus(bookId, status);
            if (result.isSuccess()) {
                logOp = "修改图书状态";
                logDetail = old == null ? "将图书 id=" + bookId + (status == 1 ? "上架" : "下架")
                        : "将图书《" + old.getTitle() + "》" + (status == 1 ? "上架" : "下架");
            }
        } else if ("increaseStock".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            int quantity = parseInt(request.getParameter("quantity"), 0);
            Book old = bookService.findById(bookId);
            result = bookService.increaseStock(bookId, quantity);
            if (result.isSuccess()) {
                logOp = "增加藏量";
                logDetail = old == null ? "增加图书 id=" + bookId + " 藏量 " + quantity + " 本"
                        : "增加图书《" + old.getTitle() + "》藏量 " + quantity + " 本";
            }
        } else if ("reportLoss".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            Book old = bookService.findById(bookId);
            result = bookService.reportLoss(bookId);
            if (result.isSuccess()) {
                logOp = "遗失登记";
                logDetail = old == null ? "图书 id=" + bookId + " 遗失登记"
                        : "图书《" + old.getTitle() + "》遗失登记";
            }
        } else if ("reportDamage".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            Book old = bookService.findById(bookId);
            result = bookService.reportDamage(bookId);
            if (result.isSuccess()) {
                logOp = "损坏报损";
                logDetail = old == null ? "图书 id=" + bookId + " 损坏报损"
                        : "图书《" + old.getTitle() + "》损坏报损";
            }
        } else {
            result = Result.fail("未知操作");
        }

        // 后台写操作统一记录日志
        if (result != null && result.isSuccess() && logOp != null) {
            OperationLogUtil.log(request, logOp, logDetail);
        }
        redirectWithMsg(request, response, result != null ? result.getMsg() : "操作失败");
    }

    /**
     * 处理封面上传：仅允许 jpg/png，UUID 重命名杜绝路径穿越与文件名注入。
     *
     * @return 相对路径（无封面时返回 null）
     */
    private String handleCover(Part coverPart) throws IOException {
        if (coverPart == null) {
            return null;
        }
        String fileName = coverPart.getSubmittedFileName();
        if (fileName == null || fileName.trim().isEmpty() || coverPart.getSize() <= 0) {
            return null;
        }
        String ext = getExt(fileName);
        String contentType = coverPart.getContentType();
        boolean extOk = "jpg".equals(ext) || "png".equals(ext);
        boolean typeOk = "image/jpeg".equalsIgnoreCase(contentType) || "image/png".equalsIgnoreCase(contentType);
        if (!extOk || !typeOk) {
            throw new IllegalArgumentException("封面仅支持 jpg/png 格式");
        }

        String newName = UUID.randomUUID().toString().replace("-", "") + "." + ext;
        String realDir = getServletContext().getRealPath("/images/cover");
        if (realDir == null) {
            throw new IllegalArgumentException("封面上传目录不可用");
        }
        File dir = new File(realDir);
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IllegalArgumentException("封面上传目录创建失败");
        }
        coverPart.write(new File(dir, newName).getAbsolutePath());
        return "/images/cover/" + newName;
    }

    private String getExt(String fileName) {
        int dot = fileName.lastIndexOf('.');
        if (dot >= 0 && dot < fileName.length() - 1) {
            return fileName.substring(dot + 1).toLowerCase();
        }
        return "";
    }

    private Date parseDate(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        try {
            return java.sql.Date.valueOf(s.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }

    private void redirectWithMsg(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        request.getSession().setAttribute("bookMsg", msg == null ? "操作失败" : msg);
        response.sendRedirect(request.getContextPath() + "/admin/bookManage");
    }
}
