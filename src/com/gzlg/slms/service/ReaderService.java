package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.Reader;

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
}
