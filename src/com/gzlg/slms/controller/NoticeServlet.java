package com.gzlg.slms.controller;

import com.gzlg.slms.entity.Notice;
import com.gzlg.slms.service.NoticeService;
import com.gzlg.slms.service.impl.NoticeServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 图书馆管理规则公告详情页（平台首页公告的二级页面）
 * GET /notice?id=公告ID
 */
@WebServlet("/notice")
public class NoticeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final NoticeService noticeService = new NoticeServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        int id = 0;
        try {
            id = Integer.parseInt(idParam);
        } catch (NumberFormatException ignored) {
            // 非法参数按不存在处理
        }

        Notice notice = noticeService.getById(id);
        if (notice == null) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        request.setAttribute("notice", notice);
        // 右侧公告列表（当前公告在页面中高亮）
        request.setAttribute("noticeList", noticeService.listAll());
        // 供详情页「返回列表」及顶部品牌链接使用
        request.setAttribute("ctx", request.getContextPath());
        request.getRequestDispatcher("/noticeDetail.jsp").forward(request, response);
    }
}
