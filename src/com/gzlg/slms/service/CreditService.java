package com.gzlg.slms.service;

import com.gzlg.slms.entity.CreditLog;

import java.util.List;

/**
 * 信用分流水业务接口（组员D）
 */
public interface CreditService {

    /**
     * 读者本人信用分变更流水（仅本人数据）
     */
    List<CreditLog> myCreditLogs(int readerId);
}
