package com.gzlg.slms.dao;

import com.gzlg.slms.entity.OperationLog;

import java.util.List;

/**
 * 操作日志数据访问接口
 */
public interface OperationLogDao {

    int insert(OperationLog log);

    List<OperationLog> findAll();

    /** 操作日志总数 */
    int count();

    /** 分页查询，按时间倒序 */
    List<OperationLog> findPage(int offset, int limit);
}
