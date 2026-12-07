package com.gzlg.slms.filter;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 后台权限过滤器：读者访问 /admin/* 返回无权限提示。
 * 执行顺序在 LoginFilter 之后（由 web.xml 声明顺序保证），
 * 到达此处若仍无 admin 登录态，即为读者越权访问后台。
 */
public class AdminFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        String ctx = req.getContextPath();
        String uri = req.getRequestURI();

        // 放行后台登录入口（登录页与登录 Servlet）
        if (uri.equals(ctx + "/admin/login.jsp") || uri.equals(ctx + "/admin/login")) {
            chain.doFilter(request, response);
            return;
        }

        // 无 admin 登录态 -> 读者越权访问后台，返回无权限提示
        if (session == null || session.getAttribute("admin") == null) {
            req.setAttribute("msg", "您没有权限访问后台管理页面");
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
