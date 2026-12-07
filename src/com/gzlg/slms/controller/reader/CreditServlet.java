package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.BorrowQuota;
import com.gzlg.slms.entity.CreditLog;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.BorrowService;
import com.gzlg.slms.service.CreditService;
import com.gzlg.slms.service.impl.BorrowServiceImpl;
import com.gzlg.slms.service.impl.CreditServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 信用分流水入口（组员D）
 * GET /reader/credit  额度概览 + 本人信用分变更流水
 */
@WebServlet("/reader/credit")
public class CreditServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CreditService creditService = new CreditServiceImpl();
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

        // 额度快照由信用分实时推导（复用 B 的 BorrowService，不落库）
        BorrowQuota quota = borrowService.quota(reader.getReaderId());
        List<CreditLog> logs = creditService.myCreditLogs(reader.getReaderId());
        request.setAttribute("quota", quota);
        request.setAttribute("creditLogs", logs);
        request.getRequestDispatcher("/reader/myCredit.jsp").forward(request, response);
    }
}
