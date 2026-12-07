package com.gzlg.slms.util;

import com.gzlg.slms.dao.OperationLogDao;
import com.gzlg.slms.dao.impl.OperationLogDaoImpl;
import com.gzlg.slms.entity.Admin;
import com.gzlg.slms.entity.OperationLog;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * 操作日志公共工具：后台每个写操作必须调用 log() 写入 operation_log
 */
public class OperationLogUtil {

    private static final OperationLogDao operationLogDao = new OperationLogDaoImpl();

    /**
     * 记录一条操作日志（自动获取当前登录管理员与客户端 IP）
     *
     * @param request   当前请求
     * @param operation 操作名称，如 "新增图书"
     * @param detail    操作详情，如 "新增图书《xxx》"
     */
    public static void log(HttpServletRequest request, String operation, String detail) {
        HttpSession session = request.getSession(false);
        Admin admin = null;
        if (session != null) {
            admin = (Admin) session.getAttribute("admin");
        }

        OperationLog log = new OperationLog();
        if (admin != null) {
            log.setAdminId(admin.getAdminId());
            log.setAdminName(admin.getUsername());
        }
        log.setOperation(operation);
        log.setDetail(detail);
        log.setIp(getClientIp(request));
        operationLogDao.insert(log);
    }

    private static String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip != null && !ip.trim().isEmpty() && !"unknown".equalsIgnoreCase(ip)) {
            int idx = ip.indexOf(',');
            return idx > 0 ? ip.substring(0, idx).trim() : ip.trim();
        }
        return request.getRemoteAddr();
    }
}
