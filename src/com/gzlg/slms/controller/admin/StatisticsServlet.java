package com.gzlg.slms.controller.admin;

import com.gzlg.slms.service.StatisticsService;
import com.gzlg.slms.service.impl.StatisticsServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 统计报表（组员D，管理员端）
 * GET /admin/statistics  表格视图：借阅排行/逾期清单/按日借还量/藏量对比
 */
@WebServlet("/admin/statistics")
public class StatisticsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final StatisticsService statisticsService = new StatisticsServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("topBorrowed", statisticsService.topBorrowed(10));
        request.setAttribute("overdueList", statisticsService.overdueList());
        request.setAttribute("dailyStat", statisticsService.dailyBorrowReturn());
        request.setAttribute("stockList", statisticsService.stockCompare());

        String view = "chart".equals(request.getParameter("type"))
                ? "/admin/statisticsChart.jsp" : "/admin/statistics.jsp";
        request.getRequestDispatcher(view).forward(request, response);
    }
}
