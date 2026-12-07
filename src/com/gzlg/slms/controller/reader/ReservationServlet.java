package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.service.ReservationService;
import com.gzlg.slms.service.impl.ReservationServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 读者预约入口（组员D）
 * GET  /reader/reservation           我的预约列表
 * POST /reader/reservation           action=reserve 创建预约（参数 bookId）
 */
@WebServlet("/reader/reservation")
public class ReservationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReservationService reservationService = new ReservationServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 取出取消预约的一次性提示（PRG 模式，避免刷新重复操作）
        Object flashMsg = session.getAttribute("flashMsg");
        if (flashMsg != null) {
            request.setAttribute("msg", flashMsg);
            request.setAttribute("msgOk", session.getAttribute("flashOk"));
            session.removeAttribute("flashMsg");
            session.removeAttribute("flashOk");
        }

        List<Reservation> list = reservationService.myReservations(reader.getReaderId());
        request.setAttribute("myReservations", list);
        request.getRequestDispatcher("/reader/myReservations.jsp").forward(request, response);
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
        if ("reserve".equals(action)) {
            int bookId = parseInt(request.getParameter("bookId"), 0);
            Result result = reservationService.reserve(reader.getReaderId(), bookId);

            // PRG：结果放 Session 一次性提示，重定向回详情页，刷新不重复预约
            session.setAttribute("flashMsg", result.getMsg());
            session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
            response.sendRedirect(request.getContextPath() + "/reader/book?id=" + bookId);
        } else if ("cancel".equals(action)) {
            int reservationId = parseInt(request.getParameter("reservationId"), 0);
            Result result = reservationService.cancel(reader.getReaderId(), reservationId);

            // PRG：取消后重定向回「我的预约」页，由 doGet 读取 flash 展示
            session.setAttribute("flashMsg", result.getMsg());
            session.setAttribute("flashOk", Boolean.valueOf(result.isSuccess()));
            response.sendRedirect(request.getContextPath() + "/reader/reservation");
        } else {
            response.sendRedirect(request.getContextPath() + "/reader/reservation");
        }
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
