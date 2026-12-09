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

    @Override
    public Result resetPassword(int readerId) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        if (readerDao.updatePassword(readerId, PasswordUtil.sha256("abc123")) <= 0) {
            return Result.fail("重置密码失败");
        }
        return Result.ok("密码已重置为 abc123");
    }

    @Override
    public Result updateProfile(int readerId, String name, String email, String college) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        String n = name == null ? "" : name.trim();
        if (n.isEmpty()) {
            return Result.fail("姓名不能为空");
        }
        if (n.length() > 50) {
            return Result.fail("姓名不能超过50个字符");
        }
        String e = email == null ? "" : email.trim();
        if (e.length() > 100) {
            return Result.fail("邮箱不能超过100个字符");
        }
        if (!e.isEmpty() && !e.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$")) {
            return Result.fail("邮箱格式不正确");
        }
        String c = college == null ? "" : college.trim();
        if (c.length() > 50) {
            return Result.fail("学院不能超过50个字符");
        }
        if (readerDao.updateProfile(readerId, n, e, c) <= 0) {
            return Result.fail("保存失败，请重试");
        }
        r.setName(n);
        r.setEmail(e.isEmpty() ? null : e);
        r.setCollege(c.isEmpty() ? null : c);
        return Result.ok(r);
    }

    @Override
    public Result changePassword(int readerId, String oldPassword, String newPassword, String confirmPassword) {
        Reader r = readerDao.findById(readerId);
        if (r == null) {
            return Result.fail("读者不存在");
        }
        if (oldPassword == null || oldPassword.isEmpty()) {
            return Result.fail("请输入原密码");
        }
        if (!PasswordUtil.sha256(oldPassword).equals(r.getPassword())) {
            return Result.fail("原密码不正确");
        }
        if (!PasswordUtil.isValid(newPassword)) {
            return Result.fail("新密码须为6-16位且同时包含字母和数字");
        }
        if (newPassword.equals(oldPassword)) {
            return Result.fail("新密码不能与原密码相同");
        }
        if (confirmPassword == null || !confirmPassword.equals(newPassword)) {
            return Result.fail("两次输入的新密码不一致");
        }
        if (readerDao.updatePassword(readerId, PasswordUtil.sha256(newPassword)) <= 0) {
            return Result.fail("修改密码失败，请重试");
        }
        return Result.ok("密码修改成功");
    }
}
