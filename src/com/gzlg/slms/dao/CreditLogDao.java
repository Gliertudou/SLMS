package com.gzlg.slms.dao;

import com.gzlg.slms.entity.CreditLog;

import java.util.List;

/**
 * 信用分流水数据访问接口（组员D：本人信用分变更流水）
 */
public interface CreditLogDao {

    /**
     * 查询读者本人信用分变更流水，按时间倒序
     */
    List<CreditLog> findByReader(int readerId);
}
