package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Reader;

/**
 * 读者信用信息读取（组员B/D共用，不改动组员A的 ReaderDao）
 */
public interface ReaderCreditDao {

    /**
     * 按主键查询读者（用于取最新 credit_score / status，Session 中的对象可能已过期）
     */
    Reader findById(int readerId);
}
