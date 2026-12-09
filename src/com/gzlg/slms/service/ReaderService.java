package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;

import java.util.List;

/**
 * 读者业务接口
 */
public interface ReaderService {

    /**
     * 读者注册（校验手机号唯一、密码格式，默认信用分100、状态正常）
     * 成功时 data 为注册后的 Reader（含生成的卡号）
     */
    Result register(Reader reader);

    /**
     * 读者登录（account 支持手机号或卡号）
     * 成功时 data 为 Reader 对象
     */
    Result login(String account, String password);

    /**
     * 按卡号/姓名/学院组合查询读者列表
     */
    List<Reader> list(String cardNo, String name, String college);

    Reader getById(int readerId);

    /**
     * 冻结：状态置为停借(0)
     */
    Result freeze(int readerId);

    /**
     * 解冻：状态置为正常(1)
     */
    Result unfreeze(int readerId);

    /**
     * 注销：校验无在借、无未缴罚金后置为注销(2)
     */
    Result cancel(int readerId);

    /**
     * 管理员重置读者密码为默认值 abc123
     */
    Result resetPassword(int readerId);

    /**
     * 读者修改个人资料（姓名、邮箱、学院）
     * 成功时 data 为更新后的 Reader
     */
    Result updateProfile(int readerId, String name, String email, String college);

    /**
     * 读者修改密码（校验原密码、新密码格式与确认一致性）
     */
    Result changePassword(int readerId, String oldPassword, String newPassword, String confirmPassword);
}
