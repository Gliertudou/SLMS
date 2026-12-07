package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.ReaderDao;
import com.gzlg.slms.dao.impl.ReaderDaoImpl;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.util.PasswordUtil;

/**
 * 读者业务实现
 */
public class ReaderServiceImpl implements ReaderService {

    private final ReaderDao readerDao = new ReaderDaoImpl();

    @Override
    public Result register(Reader reader) {
        // 1. 手机号唯一校验
        if (readerDao.findByPhone(reader.getPhone()) != null) {
            return Result.fail("该手机号已注册");
        }
        // 2. 密码格式校验
        if (!PasswordUtil.isValid(reader.getPassword())) {
            return Result.fail("密码须为6-16位且同时包含字母和数字");
        }
        // 3. 设置默认值并加密密码
        reader.setPassword(PasswordUtil.sha256(reader.getPassword()));
        reader.setCreditScore(100);
        reader.setStatus(1);

        // 4. 插入（card_no 先用唯一临时值占位，NOT NULL 约束）
        reader.setCardNo("T" + System.currentTimeMillis());
        int readerId = readerDao.insert(reader);
        if (readerId <= 0) {
            return Result.fail("注册失败，请重试");
        }

        // 5. 回填正式卡号：R + 6位数字（基于自增ID，保证唯一）
        String cardNo = "R" + String.format("%06d", 100000 + readerId);
        readerDao.updateCardNo(readerId, cardNo);
        reader.setReaderId(readerId);
        reader.setCardNo(cardNo);
        return Result.ok(reader);
    }

    @Override
    public Result login(String account, String password) {
        if (account == null || account.trim().isEmpty() || password == null || password.isEmpty()) {
            return Result.fail("请输入账号和密码");
        }
        // 11位纯数字视为手机号，否则视为卡号
        Reader reader;
        String acc = account.trim();
        if (acc.matches("\\d{11}")) {
            reader = readerDao.findByPhone(acc);
        } else {
            reader = readerDao.findByCardNo(acc);
        }
        if (reader == null) {
            return Result.fail("账号不存在");
        }
        if (!PasswordUtil.sha256(password).equals(reader.getPassword())) {
            return Result.fail("密码错误");
        }
        if (reader.getStatus() == 2) {
            return Result.fail("该账号已注销，请联系管理员");
        }
        // 更新最后登录时间
        readerDao.updateLastLoginTime(reader.getReaderId());
        return Result.ok(reader);
    }
}
