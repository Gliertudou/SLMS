package com.gzlg.slms.controller.admin;

import com.gzlg.slms.dao.OperationLogDao;
import com.gzlg.slms.dao.impl.OperationLogDaoImpl;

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

    private final OperationLogDao operationLogDao = new OperationLogDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("logs", operationLogDao.findAll());
        request.getRequestDispatcher("/admin/operationLog.jsp").forward(request, response);
    }
}
