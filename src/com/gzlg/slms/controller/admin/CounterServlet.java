package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.BorrowRecord;
import com.gzlg.slms.service.CounterService;
import com.gzlg.slms.service.impl.CounterServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.util.List;

/**
 * 借还柜台：凭卡号代借、凭ISBN代还、遗失赔偿
 * action: borrow / return / reportLoss
 */
@WebServlet("/admin/counter")
public class CounterServlet extends HttpServlet {

    private final CounterService counterService = new CounterServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("counterMsg");
        if (msg != null) {
            request.setAttribute("msg", msg);
            session.removeAttribute("counterMsg");
        }

        // 代还：按 ISBN 查询在借记录
        String isbn = request.getParameter("isbn");
        if (isbn != null && !isbn.trim().isEmpty()) {
            String key = isbn.trim();
            List<BorrowRecord> returnList = counterService.findActiveByIsbn(key);
            request.setAttribute("returnList", returnList);
            request.setAttribute("returnIsbn", key);
        }
        request.getRequestDispatcher("/admin/counter.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        Result result = null;
        String logOp = null;
        String logDetail = null;
        String backIsbn = null;

        if ("borrow".equals(action)) {
            String cardNo = request.getParameter("cardNo");
            String isbn = request.getParameter("isbn");
            result = counterService.borrow(cardNo, isbn);
            if (result.isSuccess()) {
                logOp = "柜台代借";
                logDetail = "代借 ISBN=" + isbn + " 卡号=" + cardNo;
            }
        } else if ("return".equals(action)) {
            int borrowId = parseInt(request.getParameter("borrowId"), 0);
            backIsbn = request.getParameter("returnIsbn");
            result = counterService.returnBook(borrowId);
            if (result.isSuccess()) {
                logOp = "柜台代还";
                logDetail = "代还借阅记录 borrowId=" + borrowId;
            }
        } else if ("reportLoss".equals(action)) {
            int borrowId = parseInt(request.getParameter("borrowId"), 0);
            backIsbn = request.getParameter("returnIsbn");
            BigDecimal amount = parseAmount(request.getParameter("amount"));
            result = counterService.reportLoss(borrowId, amount);
            if (result.isSuccess()) {
                logOp = "遗失赔偿";
                logDetail = "遗失赔偿 borrowId=" + borrowId + " 金额=" + (amount == null ? "?" : amount);
            }
        } else {
            result = Result.fail("未知操作");
        }

        if (result != null && result.isSuccess() && logOp != null) {
            OperationLogUtil.log(request, logOp, logDetail);
        }
        redirectWithMsg(request, response, result != null ? result.getMsg() : "操作失败", backIsbn);
    }

    private BigDecimal parseAmount(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        try {
            return new BigDecimal(s.trim());
        } catch (NumberFormatException e) {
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

    private void redirectWithMsg(HttpServletRequest request, HttpServletResponse response,
                                 String msg, String backIsbn) throws IOException {
        request.getSession().setAttribute("counterMsg", msg == null ? "操作失败" : msg);
        String url = request.getContextPath() + "/admin/counter";
        if (backIsbn != null && !backIsbn.trim().isEmpty()) {
            url += "?isbn=" + URLEncoder.encode(backIsbn.trim(), "UTF-8");
        }
        response.sendRedirect(url);
    }
}
