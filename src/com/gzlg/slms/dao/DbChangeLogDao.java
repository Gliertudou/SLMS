package com.gzlg.slms.dao;

import com.gzlg.slms.entity.DbChangeLog;

import java.util.List;
import java.util.Map;

/**
 * 数据库修改日志（触发器审计）数据访问
 */
public interface DbChangeLogDao {

    /** 组合条件计数：表名 / 操作类型 / 来源端 / 操作者关键字，空值表示不限 */
    int count(String tableName, String operation, String side, String actor);

    /** 组合条件分页查询，按日志ID倒序（最新在前） */
    List<DbChangeLog> findPage(String tableName, String operation, String side, String actor,
                               int offset, int limit);

    /** 按日志ID取单条详情 */
    DbChangeLog findById(long logId);

    /** 日志中出现过的表名（去重），供“表名”下拉框 */
    List<String> listTables();

    /** 按操作类型统计条数，供页头汇总 */
    Map<String, Integer> countByOperation();
}
