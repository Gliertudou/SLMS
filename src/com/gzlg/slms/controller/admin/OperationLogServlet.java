package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.dao.OperationLogDao;
import com.gzlg.slms.dao.impl.OperationLogDaoImpl;
import com.gzlg.slms.entity.OperationLog;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 操作日志查询
 */
@WebServlet("/admin/operationLog")
public class OperationLogServlet extends HttpServlet {

    private static final int PAGE_SIZE = 10;

    private final OperationLogDao operationLogDao = new OperationLogDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int page = parseInt(request.getParameter("page"), 1);
        int totalCount = operationLogDao.count();
        int fixedPage = PageBean.normalizePageNo(page, PAGE_SIZE, totalCount);
        int offset = (fixedPage - 1) * PAGE_SIZE;
        PageBean<OperationLog> pageBean = new PageBean<OperationLog>(
                fixedPage, PAGE_SIZE, totalCount, operationLogDao.findPage(offset, PAGE_SIZE));
        request.setAttribute("pageBean", pageBean);
        request.getRequestDispatcher("/admin/operationLog.jsp").forward(request, response);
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
