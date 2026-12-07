package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Reader;

/**
 * 读者数据访问接口
 */
public interface ReaderDao {

    /**
     * 按手机号查询读者（手机号唯一）
     */
    Reader findByPhone(String phone);

    /**
     * 按借阅卡号查询读者（卡号唯一）
     */
    Reader findByCardNo(String cardNo);

    /**
     * 新增读者，返回自增 readerId（card_no 先占位，后续由 service 回填）
     */
    int insert(Reader reader);

    /**
     * 回填正式借阅卡号
     */
    void updateCardNo(int readerId, String cardNo);

    /**
     * 更新最后登录时间
     */
    void updateLastLoginTime(int readerId);
}
