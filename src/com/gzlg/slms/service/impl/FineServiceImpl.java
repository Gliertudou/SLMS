package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.BorrowRule;
import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.BorrowDao;
import com.gzlg.slms.dao.FineDao;
import com.gzlg.slms.dao.impl.BorrowDaoImpl;
import com.gzlg.slms.dao.impl.FineDaoImpl;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.service.FineService;

import java.util.ArrayList;
import java.util.List;

/**
 * 罚金业务实现
 */
public class FineServiceImpl implements FineService {

    private final FineDao fineDao = new FineDaoImpl();
    private final BorrowDao borrowDao = new BorrowDaoImpl();

    @Override
    public List<Fine> myFines(int readerId) {
        if (readerId <= 0) {
            return new ArrayList<Fine>();
        }
        return fineDao.findByReader(readerId);
    }

    @Override
    public Result pay(int readerId, int fineId) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (fineId <= 0) {
            return Result.fail("罚金参数无效");
        }

        Fine fine = fineDao.findById(fineId);
        if (fine == null) {
            return Result.fail("罚金记录不存在");
        }
        // 本人数据隔离：不属于当前读者的罚金，提示与「不存在」一致
        if (fine.getReaderId() != readerId) {
            return Result.fail("罚金记录不存在或不属于当前读者");
        }
        if (fine.getStatus() != 1) {
            return Result.fail("该罚金已缴纳，无需重复操作");
        }

        int updated = fineDao.pay(fineId, readerId);
        if (updated <= 0) {
            return Result.fail("缴纳失败：罚金状态已变更，请刷新后重试");
        }

        Result result = Result.ok();
        result.setMsg("已缴纳罚金 " + fine.getAmount().toPlainString() + " 元");
        return result;
    }

    @Override
    public List<Fine> listAll(Integer status) {
        return fineDao.findAll(status);
    }

    @Override
    public Result add(Fine fine) {
        if (fine.getReaderId() <= 0) {
            return Result.fail("请选择读者");
        }
        if (fine.getAmount() == null || fine.getAmount().compareTo(java.math.BigDecimal.ZERO) <= 0) {
            return Result.fail("罚金金额必须大于0");
        }
        if (fine.getReason() == null || fine.getReason().trim().isEmpty()) {
            return Result.fail("请填写罚金原因");
        }
        fine.setBorrowId(null);
        fine.setStatus(1);
        if (fineDao.insert(fine) <= 0) {
            return Result.fail("登记失败，请稍后重试");
        }
        // 每笔罚金扣 5 分信用分（含冻结联动），失败不影响罚金登记结果
        borrowDao.applyCreditChange(fine.getReaderId(), -BorrowRule.FINE_CREDIT_PENALTY,
                "罚金扣分：手工登记");
        return Result.ok();
    }

    @Override
    public Result markPaid(int fineId) {
        Fine fine = fineDao.findById(fineId);
        if (fine == null) {
            return Result.fail("罚金记录不存在");
        }
        if (fine.getStatus() != 1) {
            return Result.fail("该罚金已缴纳，无需重复操作");
        }
        if (fineDao.markPaid(fineId) <= 0) {
            return Result.fail("标记缴纳失败，请稍后重试");
        }
        return Result.ok();
    }
}
