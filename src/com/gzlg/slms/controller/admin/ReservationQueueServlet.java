package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.service.ReservationQueueService;
import com.gzlg.slms.service.impl.ReservationQueueServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;

/**
 * 预约队列管理：查看某ISBN等待队列、标记到书通知
 * action: notify
 */
@WebServlet("/admin/reservationQueue")
public class ReservationQueueServlet extends HttpServlet {

    private final ReservationQueueService queueService = new ReservationQueueServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("queueMsg");
        if (msg != null) {
            request.setAttribute("msg", msg);
            session.removeAttribute("queueMsg");
        }

        String isbn = request.getParameter("isbn");
        if (isbn != null && !isbn.trim().isEmpty()) {
            String key = isbn.trim();
            List<Reservation> queue = queueService.getQueue(key);
            request.setAttribute("queue", queue);
            request.setAttribute("queueIsbn", key);
        }
        request.getRequestDispatcher("/admin/reservationQueue.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        Result result;
        String backIsbn = null;

        if ("notify".equals(action)) {
            int reservationId = parseInt(request.getParameter("reservationId"), 0);
            backIsbn = request.getParameter("returnIsbn");
            result = queueService.notify(reservationId);
            if (result.isSuccess()) {
                OperationLogUtil.log(request, "标记到书通知", "预约ID=" + reservationId);
            }
        } else {
            result = Result.fail("未知操作");
        }

        request.getSession().setAttribute("queueMsg", result.getMsg());
        String url = request.getContextPath() + "/admin/reservationQueue";
        if (backIsbn != null && !backIsbn.trim().isEmpty()) {
            url += "?isbn=" + URLEncoder.encode(backIsbn.trim(), "UTF-8");
        }
        response.sendRedirect(url);
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }
}
