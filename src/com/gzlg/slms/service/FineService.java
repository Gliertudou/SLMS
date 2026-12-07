package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Fine;

import java.util.List;

/**
 * 罚金业务接口（组员D）
 */
public interface FineService {

    /**
     * 读者本人全部罚金记录（仅本人数据）
     */
    List<Fine> myFines(int readerId);

    /**
     * 缴纳一笔本人未缴罚金（模拟缴纳，status 1→2）
     */
    Result pay(int readerId, int fineId);
}
