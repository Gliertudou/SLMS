package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.ReaderDao;
import com.gzlg.slms.dao.impl.ReaderDaoImpl;
import com.gzlg.slms.entity.Reader;
import com.gzlg.slms.service.ReaderService;
import com.gzlg.slms.util.PasswordUtil;

import java.util.List;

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
        // 内置测试账户：不走数据库，方便测试
        if ("test".equals(account.trim()) && "test123".equals(password)) {
            return Result.ok(buildTestReader());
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

    /**
     * 内置测试读者（不走数据库，方便测试）
     */
    private Reader buildTestReader() {
        Reader r = new Reader();
        r.setReaderId(0);
        r.setCardNo("TEST001");
        r.setPhone("10000000000");
        r.setName("测试读者");
        r.setGender("男");
        r.setCollege("测试学院");
        r.setCreditScore(100);
        r.setStatus(1);
        return r;
    }

    @Override
    public List<Reader> list(String cardNo, String name, String college) {
        return readerDao.findByCondition(cardNo, name, college);
    }

    @Override
    public Reader getById(int readerId) {
        return readerDao.findById(readerId);
    }

    @Override
    public Result freeze(int readerId) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        if (r.getStatus() == 2) {
            return Result.fail("该读者已注销，无法冻结");
        }
        if (r.getStatus() == 0) {
            return Result.fail("该读者已处于冻结状态");
        }
        if (readerDao.updateStatus(readerId, 0) <= 0) {
            return Result.fail("冻结失败");
        }
        return Result.ok();
    }

    @Override
    public Result unfreeze(int readerId) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        if (r.getStatus() == 2) {
            return Result.fail("该读者已注销，无法解冻");
        }
        if (r.getStatus() == 1) {
            return Result.fail("该读者已是正常状态");
        }
        if (readerDao.updateStatus(readerId, 1) <= 0) {
            return Result.fail("解冻失败");
        }
        return Result.ok();
    }

    @Override
    public Result cancel(int readerId) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        if (r.getStatus() == 2) {
            return Result.fail("该读者已注销");
        }
        // 校验无在借、无未缴罚金，给出具体原因
        int borrowing = readerDao.countActiveBorrows(readerId);
        if (borrowing > 0) {
            return Result.fail("该读者存在 " + borrowing + " 条在借记录，禁止注销");
        }
        int unpaid = readerDao.countUnpaidFines(readerId);
        if (unpaid > 0) {
            return Result.fail("该读者存在未缴罚金，禁止注销");
        }
        if (readerDao.updateStatus(readerId, 2) <= 0) {
            return Result.fail("注销失败");
        }
        return Result.ok();
    }
}
