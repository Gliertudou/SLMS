package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.BorrowRule;
import com.gzlg.slms.common.Result;
import com.gzlg.slms.dao.BorrowDao;
import com.gzlg.slms.dao.FineAppealDao;
import com.gzlg.slms.dao.FineDao;
import com.gzlg.slms.dao.impl.BorrowDaoImpl;
import com.gzlg.slms.dao.impl.FineAppealDaoImpl;
import com.gzlg.slms.dao.impl.FineDaoImpl;
import com.gzlg.slms.entity.Fine;
import com.gzlg.slms.entity.FineAppeal;
import com.gzlg.slms.service.FineAppealService;

import java.util.ArrayList;
import java.util.List;

/**
 * 罚金申诉业务实现
 */
public class FineAppealServiceImpl implements FineAppealService {

    private final FineAppealDao appealDao = new FineAppealDaoImpl();
    private final FineDao fineDao = new FineDaoImpl();
    private final BorrowDao borrowDao = new BorrowDaoImpl();

    @Override
    public Result submit(int readerId, int fineId, String reason) {
        if (readerId <= 0) {
            return Result.fail("读者信息无效，请重新登录");
        }
        if (fineId <= 0) {
            return Result.fail("罚金参数无效");
        }
        if (reason == null || reason.trim().isEmpty()) {
            return Result.fail("请填写申诉理由");
        }
        if (reason.trim().length() > 500) {
            return Result.fail("申诉理由过长（最多500字）");
        }

        Fine fine = fineDao.findById(fineId);
        if (fine == null) {
            return Result.fail("罚金记录不存在");
        }
        // 本人数据隔离
        if (fine.getReaderId() != readerId) {
            return Result.fail("罚金记录不存在或不属于当前读者");
        }
        if (fine.getStatus() != 1) {
            return Result.fail("该罚金已处理，无法申诉");
        }
        // 防重复申诉
        if (appealDao.existsPending(fineId, readerId)) {
            return Result.fail("该罚金已有待处理的申诉，请勿重复提交");
        }

        FineAppeal appeal = new FineAppeal();
        appeal.setFineId(fineId);
        appeal.setReaderId(readerId);
        appeal.setReason(reason.trim());
        appeal.setStatus(FineAppeal.STATUS_PENDING);
        if (appealDao.insert(appeal) <= 0) {
            return Result.fail("提交失败，请稍后重试");
        }
        return Result.ok();
    }

    @Override
    public List<FineAppeal> myAppeals(int readerId) {
        if (readerId <= 0) {
            return new ArrayList<FineAppeal>();
        }
        return appealDao.findByReader(readerId);
    }

    @Override
    public List<FineAppeal> listAll(Integer status) {
        return appealDao.findAll(status);
    }

    @Override
    public Result handle(int appealId, boolean approve, String note) {
        if (appealId <= 0) {
            return Result.fail("申诉参数无效");
        }
        if (note == null || note.trim().isEmpty()) {
            return Result.fail("请填写处理意见");
        }

        FineAppeal appeal = appealDao.findById(appealId);
        if (appeal == null) {
            return Result.fail("申诉记录不存在");
        }
        if (appeal.getStatus() != FineAppeal.STATUS_PENDING) {
            return Result.fail("该申诉已处理，请刷新后重试");
        }

        int status = approve ? FineAppeal.STATUS_APPROVED : FineAppeal.STATUS_REJECTED;

        // 通过时免除对应罚金，并回补该罚金扣掉的信用分
        if (approve) {
            int exempted = fineDao.markExempted(appeal.getFineId());
            if (exempted <= 0) {
                return Result.fail("免除罚金失败：罚金状态已变更，请刷新后重试");
            }
            // 回补罚金扣分（含解冻联动），失败不影响申诉处理结果
            borrowDao.applyCreditChange(appeal.getReaderId(), BorrowRule.FINE_CREDIT_PENALTY,
                    "申诉通过回补：罚金 #" + appeal.getFineId() + " 已免除");
        }

        if (appealDao.handle(appealId, status, note.trim()) <= 0) {
            return Result.fail("处理失败，请稍后重试");
        }
        return Result.ok();
    }
}
