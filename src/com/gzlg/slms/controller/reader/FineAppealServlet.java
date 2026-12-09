package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.FineAppealService;
import com.gzlg.slms.service.impl.FineAppealServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 读者罚金申诉入口
 * GET  /reader/appeal   我的申诉列表
 * POST /reader/appeal   action=submit 提交申诉（参数 fineId、reason）
 */
@WebServlet("/reader/appeal")
public class FineAppealServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final FineAppealService appealService = new FineAppealServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 取出提交的一次性提示（PRG 模式，避免刷新重复提交）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        request.setAttribute("myAppeals", appealService.myAppeals(reader.getReaderId()));
        request.getRequestDispatcher("/reader/myAppeals.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        if ("submit".equals(action)) {
            int fineId = parseInt(request.getParameter("fineId"), 0);
            String reason = request.getParameter("reason");
            Result result = appealService.submit(reader.getReaderId(), fineId, reason);
            session.setAttribute("flashMsg", result.getMsg());
            session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
        }
        response.sendRedirect(request.getContextPath() + "/reader/appeal");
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
