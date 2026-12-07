package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.service.impl.ReaderServiceImpl;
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
 * 读者管理：组合查询、冻结/解冻、注销
 * action: freeze / unfreeze / cancel
 */
@WebServlet("/admin/readerManage")
public class ReaderManageServlet extends HttpServlet {

    private final ReaderService readerService = new ReaderServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 读取一次性提示消息
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("readerMsg");
        if (msg != null) {
            request.setAttribute("msg", msg);
            session.removeAttribute("readerMsg");
        }

        String cardNo = request.getParameter("cardNo");
        String name = request.getParameter("name");
        String college = request.getParameter("college");
        List<Reader> readerList = readerService.list(cardNo, name, college);
        request.setAttribute("readerList", readerList);
        request.setAttribute("cardNo", cardNo == null ? "" : cardNo);
        request.setAttribute("name", name == null ? "" : name);
        request.setAttribute("college", college == null ? "" : college);
        request.getRequestDispatcher("/admin/readerManage.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        int readerId = parseInt(request.getParameter("readerId"), 0);
        Reader old = readerService.getById(readerId);

        Result result;
        String logOp = null;
        String logDetail = null;

        if ("freeze".equals(action)) {
            result = readerService.freeze(readerId);
            if (result.isSuccess()) {
                logOp = "冻结读者";
                logDetail = readerDesc(old, readerId);
            }
        } else if ("unfreeze".equals(action)) {
            result = readerService.unfreeze(readerId);
            if (result.isSuccess()) {
                logOp = "解冻读者";
                logDetail = readerDesc(old, readerId);
            }
        } else if ("cancel".equals(action)) {
            result = readerService.cancel(readerId);
            if (result.isSuccess()) {
                logOp = "注销读者";
                logDetail = readerDesc(old, readerId);
            }
        } else {
            result = Result.fail("未知操作");
        }

        // 后台写操作统一记录日志
        if (result != null && result.isSuccess() && logOp != null) {
            OperationLogUtil.log(request, logOp, logDetail);
        }
        redirectWithMsg(request, response, result != null ? result.getMsg() : "操作失败");
    }

    private String readerDesc(Reader r, int readerId) {
        return r == null ? "id=" + readerId : r.getName() + "（卡号 " + r.getCardNo() + "）";
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return def;
        }
    }

    private void redirectWithMsg(HttpServletRequest request, HttpServletResponse response, String msg)
            throws IOException {
        request.getSession().setAttribute("readerMsg", msg == null ? "操作失败" : msg);
        response.sendRedirect(request.getContextPath() + "/admin/readerManage");
    }
}
