package com.gzlg.slms.controller.reader;

import com.gzlg.slms.common.BorrowQuota;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.entity.Reservation;
import com.gzlg.slms.service.BorrowService;
import com.gzlg.slms.service.FineService;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.service.ReservationService;
import com.gzlg.slms.service.impl.BorrowServiceImpl;
import com.gzlg.slms.service.impl.FineServiceImpl;
import com.gzlg.slms.service.impl.ReaderServiceImpl;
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
 * 读者端首页（借阅概览统计 + 快捷入口）
 * 访问路径：/reader/home
 */
@WebServlet("/reader/home")
public class ReaderHomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final BorrowService borrowService = new BorrowServiceImpl();
    private final ReservationService reservationService = new ReservationServiceImpl();
    private final FineService fineService = new FineServiceImpl();
    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Reader reader = (Reader) session.getAttribute("reader");
        if (reader == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int readerId = reader.getReaderId();

        // 同步最新账号状态：管理员冻结 / 解冻后，刷新首页即可看到提示，无需重新登录
        if (readerId > 0) {
            Reader latest = readerService.getById(readerId);
            if (latest != null) {
                reader = latest;
                session.setAttribute("reader", reader);
            }
        }

        // 借阅额度（在借 / 剩余可借）
        BorrowQuota quota = borrowService.quota(readerId);

        // 进行中预约（等待 + 已通知）
        int activeReservations = 0;
        List<Reservation> reservations = reservationService.myReservations(readerId);
        if (reservations != null) {
            for (Reservation r : reservations) {
                int s = r.getStatus();
                if (s == 1 || s == 2) {
                    activeReservations++;
                }
            }
        }

        // 未缴罚金笔数
        int unpaidFines = 0;
        List<Fine> fines = fineService.myFines(readerId);
        if (fines != null) {
            for (Fine f : fines) {
                if (f.getStatus() == 1) {
                    unpaidFines++;
                }
            }
        }

        request.setAttribute("quota", quota);
        request.setAttribute("activeReservations", activeReservations);
        request.setAttribute("unpaidFines", unpaidFines);
        request.getRequestDispatcher("/reader/index.jsp").forward(request, response);
    }
}
