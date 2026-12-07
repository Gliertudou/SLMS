package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Fine;

import java.util.List;

/**
 * 罚金数据访问接口（组员D：本人罚金查询与缴纳）
 */
public interface FineDao {

    /**
     * 查询读者本人全部罚金（关联书名），按产生时间倒序
     */
    List<Fine> findByReader(int readerId);

    /**
     * 按罚金ID查询（含关联书名），用于缴纳前校验归属
     */
    Fine findById(int fineId);

    /**
     * 缴纳：status 1→2 并写入 pay_time（带 reader_id 归属校验，防越权）
     *
     * @return 受影响行数（0 表示不存在/非本人/已缴纳）
     */
    int pay(int fineId, int readerId);
}
