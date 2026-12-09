package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.FineAppeal;
import com.gzlg.slms.service.FineAppealService;
import com.gzlg.slms.service.impl.FineAppealServiceImpl;
import com.gzlg.slms.util.OperationLogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 管理员罚金申诉管理：查询、处理（通过/驳回）
 */
@WebServlet("/admin/appealManage")
public class AppealManageServlet extends HttpServlet {

    private final FineAppealService appealService = new FineAppealServiceImpl();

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
        List<FineAppeal> appealList = appealService.listAll(status);
        request.setAttribute("appealList", appealList);
        request.setAttribute("status", status);
        request.getRequestDispatcher("/admin/appealManage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("handle".equals(action)) {
            int appealId = parseInt(request.getParameter("appealId"), 0);
            boolean approve = "1".equals(request.getParameter("approve"));
            String note = request.getParameter("note");

            Result result = appealService.handle(appealId, approve, note);
            if (result.isSuccess()) {
                OperationLogUtil.log(request, approve ? "申诉通过" : "申诉驳回",
                        "申诉ID=" + appealId + "，" + (approve ? "已免除罚金" : "驳回") + "，意见=" + note);
                session.setAttribute("msg", approve ? "已通过申诉并免除罚金" : "已驳回申诉");
            } else {
                session.setAttribute("msg", result.getMsg());
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/appealManage");
    }

    private int parseInt(String v, int def) {
        try {
            return Integer.parseInt(v);
        } catch (Exception e) {
            return def;
        }
    }
}
