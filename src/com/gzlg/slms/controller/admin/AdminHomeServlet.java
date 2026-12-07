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
 * 后台首页（数据概览统计 + 快捷入口）
 * 访问路径：/admin/home
 */
@WebServlet("/admin/home")
public class AdminHomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final StatisticsService statisticsService = new StatisticsServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("overview", statisticsService.overview());
        request.getRequestDispatcher("/admin/index.jsp").forward(request, response);
    }
}
