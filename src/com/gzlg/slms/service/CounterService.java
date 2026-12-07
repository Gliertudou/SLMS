package com.gzlg.slms.service;

import com.gzlg.slms.common.Result;
import com.gzlg.slms.entity.BorrowRecord;

import java.math.BigDecimal;
import java.util.List;

/**
 * 借还柜台业务接口（组员C）
 * 代借/代还复用组员B的 BorrowService；遗失赔偿为柜台特有逻辑。
 */
public interface CounterService {

    /**
     * 柜台代借：凭卡号 + ISBN
     */
    Result borrow(String cardNo, String isbn);

    /**
     * 柜台代还：凭借阅记录ID（不校验读者归属，复用B的 returnByBorrowId）
     */
    Result returnBook(int borrowId);

    /**
     * 按 ISBN 查询在借记录（代还选择用）
     */
    List<BorrowRecord> findActiveByIsbn(String isbn);

    /**
     * 遗失赔偿：关闭借阅记录 + 核减库存 + 写入赔偿罚金（金额由管理员录入）
     */
    Result reportLoss(int borrowId, BigDecimal amount);
}
