package com.gzlg.slms.controller.admin;

import com.gzlg.slms.common.FieldDiff;
import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.dao.DbChangeLogDao;
import com.gzlg.slms.dao.impl.DbChangeLogDaoImpl;
import com.gzlg.slms.entity.DbChangeLog;
import com.gzlg.slms.util.JsonRowDiff;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * 数据库修改日志查询（触发器审计）
 * 列表：按表名 / 操作类型 / 来源端 / 操作者关键字组合筛选，分页显示；
 * 详情：/admin/changeLog?id=日志ID 查看该次修改的字段级前后对比。
 */
@WebServlet("/admin/changeLog")
public class ChangeLogServlet extends HttpServlet {

    private static final int PAGE_SIZE = 15;

    private final DbChangeLogDao changeLogDao = new DbChangeLogDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String table = trimToNull(request.getParameter("table"));
        String operation = normalizeOperation(request.getParameter("operation"));
        String side = normalizeSide(request.getParameter("side"));
        String actor = trimToNull(request.getParameter("actor"));

        // 详情：按日志ID取单条，并计算字段级差异
        long detailId = parseLong(request.getParameter("id"), 0L);
        if (detailId > 0) {
            DbChangeLog detail = changeLogDao.findById(detailId);
            if (detail != null) {
                request.setAttribute("detail", detail);
                request.setAttribute("diffs", JsonRowDiff.diff(detail.getOldData(), detail.getNewData()));
            }
        }

        int totalCount = changeLogDao.count(table, operation, side, actor);
        int page = parseInt(request.getParameter("page"), 1);
        int fixedPage = PageBean.normalizePageNo(page, PAGE_SIZE, totalCount);
        int offset = (fixedPage - 1) * PAGE_SIZE;
        PageBean<DbChangeLog> pageBean = new PageBean<DbChangeLog>(
                fixedPage, PAGE_SIZE, totalCount,
                changeLogDao.findPage(table, operation, side, actor, offset, PAGE_SIZE));

        Map<String, Integer> opStat = changeLogDao.countByOperation();

        request.setAttribute("pageBean", pageBean);
        request.setAttribute("opStat", opStat);
        request.setAttribute("tables", changeLogDao.listTables());
        request.setAttribute("table", table == null ? "" : table);
        request.setAttribute("operation", operation == null ? "" : operation);
        request.setAttribute("side", side == null ? "" : side);
        request.setAttribute("actor", actor == null ? "" : actor);
        request.getRequestDispatcher("/admin/changeLog.jsp").forward(request, response);
    }

    /** 操作类型白名单，非法值视为不限 */
    private String normalizeOperation(String value) {
        if (value == null) {
            return null;
        }
        String v = value.trim().toUpperCase();
        if ("INSERT".equals(v) || "UPDATE".equals(v) || "DELETE".equals(v)) {
            return v;
        }
        return null;
    }

    /** 来源端白名单，非法值视为不限 */
    private String normalizeSide(String value) {
        if (value == null) {
            return null;
        }
        String v = value.trim().toLowerCase();
        if ("reader".equals(v) || "admin".equals(v) || "system".equals(v)) {
            return v;
        }
        return null;
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String v = value.trim();
        return v.length() == 0 ? null : v;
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

    private long parseLong(String value, long defaultValue) {
        if (value == null || value.trim().length() == 0) {
            return defaultValue;
        }
        try {
            return Long.parseLong(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
