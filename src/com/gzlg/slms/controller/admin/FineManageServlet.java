package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.FineService;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.service.impl.FineServiceImpl;
import com.gzlg.slms.service.impl.ReaderServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * 管理员罚金管理：查询、登记、标记已缴
 */
@WebServlet("/admin/fineManage")
public class FineManageServlet extends HttpServlet {

    private final FineService fineService = new FineServiceImpl();
    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer status = null;
        String s = request.getParameter("status");
        if (s != null && !s.trim().isEmpty()) {
            try {
                status = Integer.parseInt(s);
            } catch (NumberFormatException ignored) {
                status = null;
            }
        }
        List<Fine> fineList = fineService.listAll(status);
        List<Reader> readerList = readerService.list("", "", "");
        request.setAttribute("fineList", fineList);
        request.setAttribute("readerList", readerList);
        request.setAttribute("status", status);
        request.getRequestDispatcher("/admin/fineManage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("add".equals(action)) {
            int readerId = parseInt(request.getParameter("readerId"), 0);
            BigDecimal amount = parseBigDecimal(request.getParameter("amount"));
            String reason = request.getParameter("reason");

            Fine fine = new Fine();
            fine.setReaderId(readerId);
            fine.setAmount(amount);
            fine.setReason(reason);

            Result result = fineService.add(fine);
            if (result.isSuccess()) {
                OperationLogUtil.log(request, "登记罚金",
                        "读者ID=" + readerId + "，金额=" + amount.toPlainString() + "元，原因=" + reason);
                session.setAttribute("msg", "罚金登记成功");
            } else {
                session.setAttribute("msg", result.getMsg());
            }
        } else if ("markPaid".equals(action)) {
            int fineId = parseInt(request.getParameter("fineId"), 0);
            Result result = fineService.markPaid(fineId);
            if (result.isSuccess()) {
                OperationLogUtil.log(request, "标记罚金已缴", "罚金ID=" + fineId);
                session.setAttribute("msg", "已标记为已缴");
            } else {
                session.setAttribute("msg", result.getMsg());
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/fineManage");
    }

    private int parseInt(String v, int def) {
        try {
            return Integer.parseInt(v);
        } catch (Exception e) {
            return def;
        }
    }

    private BigDecimal parseBigDecimal(String v) {
        if (v == null || v.trim().isEmpty()) {
            return null;
        }
        try {
            return new BigDecimal(v.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
