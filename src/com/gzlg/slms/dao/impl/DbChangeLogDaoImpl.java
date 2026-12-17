package com.gzlg.slms.dao.impl;

import com.gzlg.slms.dao.DbChangeLogDao;
import com.gzlg.slms.entity.DbChangeLog;
import com.gzlg.slms.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 数据库修改日志数据访问实现（只读查询）
 */
public class DbChangeLogDaoImpl implements DbChangeLogDao {

    private static final String COLS =
            "log_id, table_name, operation, row_pk, old_data, new_data, actor, actor_side, change_time";

    // 按表名/操作类型/来源端/操作者统计审计记录数（分页总数）
    @Override
    public int count(String tableName, String operation, String side, String actor) {
        List<Object> params = new ArrayList<Object>();
        String sql = "SELECT COUNT(*) FROM db_change_log" + buildWhere(tableName, operation, side, actor, params);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 分页查询 db_change_log，按 log_id 倒序，支持组合条件
    @Override
    public List<DbChangeLog> findPage(String tableName, String operation, String side, String actor,
                                      int offset, int limit) {
        List<Object> params = new ArrayList<Object>();
        String sql = "SELECT " + COLS + " FROM db_change_log"
                + buildWhere(tableName, operation, side, actor, params)
                + " ORDER BY log_id DESC LIMIT ? OFFSET ?";
        List<DbChangeLog> list = new ArrayList<DbChangeLog>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int idx = bind(ps, params);
            ps.setInt(idx, limit);
            ps.setInt(idx + 1, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 按 log_id 查询单条审计记录（详情页字段级对比）
    @Override
    public DbChangeLog findById(long logId) {
        String sql = "SELECT " + COLS + " FROM db_change_log WHERE log_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, logId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 查询审计日志中出现过的去重表名（筛选下拉框）
    @Override
    public List<String> listTables() {
        String sql = "SELECT DISTINCT table_name FROM db_change_log ORDER BY table_name";
        List<String> list = new ArrayList<String>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(rs.getString(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 按 INSERT / UPDATE / DELETE 分组统计条数
    @Override
    public Map<String, Integer> countByOperation() {
        String sql = "SELECT operation, COUNT(*) AS cnt FROM db_change_log GROUP BY operation";
        Map<String, Integer> map = new LinkedHashMap<String, Integer>();
        map.put("INSERT", 0);
        map.put("UPDATE", 0);
        map.put("DELETE", 0);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString(1), rs.getInt(2));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    /**
     * 拼接组合条件（全部使用 ? 占位并绑定参数）
     */
    // 动态拼接筛选条件（全部使用 ? 占位并绑定参数）
    private String buildWhere(String tableName, String operation, String side, String actor,
                              List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        if (notBlank(tableName)) {
            where.append(" AND table_name = ?");
            params.add(tableName.trim());
        }
        if (notBlank(operation)) {
            where.append(" AND operation = ?");
            params.add(operation.trim().toUpperCase());
        }
        if (notBlank(side)) {
            where.append(" AND actor_side = ?");
            params.add(side.trim());
        }
        if (notBlank(actor)) {
            where.append(" AND actor LIKE ?");
            params.add("%" + escapeLike(actor.trim()) + "%");
        }
        return where.toString();
    }

    // 依次绑定动态条件参数，返回下一个参数占位索引
    private int bind(PreparedStatement ps, List<Object> params) throws SQLException {
        int idx = 1;
        for (Object p : params) {
            ps.setObject(idx++, p);
        }
        return idx;
    }

    // 转义 LIKE 通配符 % _ \
    private String escapeLike(String keyword) {
        return keyword.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    // 判断字符串是否为非空白
    private boolean notBlank(String s) {
        return s != null && s.trim().length() > 0;
    }

    // 将 db_change_log 结果集映射为 DbChangeLog 实体
    private DbChangeLog mapRow(ResultSet rs) throws SQLException {
        DbChangeLog log = new DbChangeLog();
        log.setLogId(rs.getLong("log_id"));
        log.setTableName(rs.getString("table_name"));
        log.setOperation(rs.getString("operation"));
        log.setRowPk(rs.getString("row_pk"));
        log.setOldData(rs.getString("old_data"));
        log.setNewData(rs.getString("new_data"));
        log.setActor(rs.getString("actor"));
        log.setActorSide(rs.getString("actor_side"));
        Timestamp ts = rs.getTimestamp("change_time");
        log.setChangeTime(ts == null ? null : new java.util.Date(ts.getTime()));
        return log;
    }
}
