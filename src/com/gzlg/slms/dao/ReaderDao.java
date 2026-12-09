package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Reader;

import java.util.List;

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

    /**
     * 按卡号/姓名/学院组合查询（条件为空则忽略该条件）
     */
    List<Reader> findByCondition(String cardNo, String name, String college);

    /**
     * 按ID查询
     */
    Reader findById(int readerId);

    /**
     * 更新读者状态（1正常/0停借/2注销）
     */
    int updateStatus(int readerId, int status);

    /**
     * 更新个人资料（姓名、邮箱、学院）
     */
    int updateProfile(int readerId, String name, String email, String college);

    /**
     * 更新密码（传入 SHA-256 哈希值）
     */
    int updatePassword(int readerId, String password);

    /**
     * 统计读者在借记录数（status=1借出 / 3逾期未还）
     */
    int countActiveBorrows(int readerId);

    /**
     * 统计读者未缴罚金数（status=1未缴）
     */
    int countUnpaidFines(int readerId);
}
