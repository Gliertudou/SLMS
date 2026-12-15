package com.gzlg.slms.filter;

import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.util.AuditContext;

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
 * 登录过滤器：未登录访问读者端(/reader/*)和后台(/admin/*)时跳转到对应登录页。
 * 后台完全未登录（既无 admin 也无 reader）跳后台登录；读者身份放行交由 AdminFilter 处理。
 */
public class LoginFilter implements Filter {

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

        if (uri.startsWith(ctx + "/admin/")) {
            // 后台：完全未登录（既无 admin 也无 reader）-> 跳后台登录页
            if (session == null || (session.getAttribute("admin") == null
                    && session.getAttribute("reader") == null)) {
                resp.sendRedirect(ctx + "/admin/login.jsp");
                return;
            }
        } else if (uri.startsWith(ctx + "/reader/")) {
            // 读者端：未登录 -> 跳读者登录
            if (session == null || session.getAttribute("reader") == null) {
                resp.sendRedirect(ctx + "/login");
                return;
            }
        }

        // 已登录：把当前操作者绑定到审计上下文，供触发器日志记录
        bindAuditActor(req);
        try {
            chain.doFilter(request, response);
        } finally {
            AuditContext.clear();
        }
    }

    /**
     * 绑定操作者身份：后台路径优先记 admin，其余记当前读者；放行到登录页的请求不设置。
     * 身份写入 AuditContext，由 DBUtil 在新建连接时带入 MySQL 会话变量。
     */
    private void bindAuditActor(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return;
        }
        Object admin = session.getAttribute("admin");
        Object reader = session.getAttribute("reader");
        boolean adminPath = req.getRequestURI().contains("/admin/");
        if (adminPath && admin instanceof Admin) {
            AuditContext.set("admin:" + ((Admin) admin).getUsername(), "admin");
        } else if (reader instanceof Reader) {
            AuditContext.set("reader:" + ((Reader) reader).getCardNo(), "reader");
        } else if (admin instanceof Admin) {
            AuditContext.set("admin:" + ((Admin) admin).getUsername(), "admin");
        }
    }

    @Override
    public void destroy() {
    }
}
