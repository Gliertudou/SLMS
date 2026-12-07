package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.FineService;
import com.gzlg.slms.service.impl.FineServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 读者罚金入口（组员D）
 * GET  /reader/fine   我的罚金列表
 * POST /reader/fine   action=pay 缴纳（参数 fineId）
 */
@WebServlet("/reader/fine")
public class FineServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final FineService fineService = new FineServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 取出缴纳的一次性提示（PRG 模式，避免刷新重复缴纳）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        List<Fine> list = fineService.myFines(reader.getReaderId());
        request.setAttribute("myFines", list);
        request.getRequestDispatcher("/reader/myFines.jsp").forward(request, response);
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

        String action = request.getParameter("action");
        if ("pay".equals(action)) {
            int fineId = parseInt(request.getParameter("fineId"), 0);
            Result result = fineService.pay(reader.getReaderId(), fineId);
            session.setAttribute("flashMsg", result.getMsg());
            session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
        }
        response.sendRedirect(request.getContextPath() + "/reader/fine");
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
