package com.gzlg.slms.dao;

import com.gzlg.slms.entity.BorrowRecord;

import java.math.BigDecimal;
import java.util.List;

/**
 * 借还柜台数据访问接口（组员C）
 * 仅负责柜台特有查询与遗失赔偿事务；代借/代还复用组员B的 BorrowService。
 */
public interface CounterDao {

    /**
     * 按 ISBN 查询在借记录（status=1借出 / 3逾期未还），关联读者姓名/书名/ISBN
     */
    List<BorrowRecord> findActiveByIsbn(String isbn);

    /**
     * 按借阅ID查询（含关联读者姓名/书名/ISBN），用于校验与展示
     */
    BorrowRecord findById(int borrowId);

    /**
     * 遗失赔偿事务：关闭借阅记录 + 核减总藏量与在借数（可借数不变）+ 写入赔偿罚金
     *
     * @return 1 成功；0 失败（记录不存在/已归还/库存异常，事务已回滚）
     */
    int reportLoss(int borrowId, BigDecimal amount, String reason);
}
