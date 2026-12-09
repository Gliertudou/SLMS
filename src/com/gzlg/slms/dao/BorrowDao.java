package com.gzlg.slms.dao;

import com.gzlg.slms.entity.BorrowRecord;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

/**
 * 借阅数据访问接口（组员B）
 * 组员C（柜台代借代还）与组员D（预约/罚金）如需复用，请通过 BorrowService 调用，不要直接依赖本 DAO。
 */
public interface BorrowDao {

    /** 还书事务失败（记录已归还/越权/异常，已回滚） */
    int RETURN_FAIL = -1;

    /**
     * 统计读者当前未归还记录数（status=1借出 / 3逾期未还），用于计算可用额度
     */
    int countActiveByReader(int readerId);

    /**
     * 读者是否已借同一 ISBN 且尚未归还（五步校验第 5 步）
     */
    boolean existsActiveSameIsbn(int readerId, String isbn);

    /**
     * 借书事务：扣减库存（borrowed_count+1、available_count-1）+ 插入借阅记录
     * 库存扣减带 available_count > 0 与 status = 1 条件，防止并发超借。
     *
     * @return 新借阅记录主键 borrow_id；0 表示失败（库存不足或异常，事务已回滚）
     */
    int borrow(BorrowRecord record);

    /**
     * 读者借阅记录总数（我的借阅分页）
     */
    int countByReader(int readerId);

    /**
     * 读者借阅记录分页（关联图书取书名/ISBN，未归还的排在前面）
     */
    List<BorrowRecord> findByReader(int readerId, int offset, int limit);

    /**
     * 按借阅ID + 读者ID 查询（还书前校验归属，防止归还他人记录）
     */
    BorrowRecord findByIdAndReader(int borrowId, int readerId);

    /**
     * 按借阅ID查询（柜台代还用，不校验归属）
     */
    BorrowRecord findById(int borrowId);

    /**
     * 查询读者对某书的指定状态预约ID（1=等待 / 2=已通知），无则 0
     */
    int findReservationId(int readerId, int bookId, int status);

    /**
     * 预约取书事务：预约置为已完成(4) + 在借数+1（不扣可借数，该复本此前即为预约保留）+ 插入借阅记录
     *
     * @return 新借阅记录主键；0 表示失败（预约状态已变更等，事务已回滚）
     */
    int borrowReserved(BorrowRecord record, int reservationId);

    /**
     * 该借阅记录是否已生成过罚金（避免重复生成罚金记录）
     */
    boolean existsFine(int borrowId);

    /**
     * 该书是否存在有效预约（status=1 等待 / 2 已通知），有预约时不允许续借
     */
    boolean existsActiveReservation(int bookId);

    /**
     * 续借：在原到期日基础上延长，续借次数 +1
     * 条件更新（status=1 且 renew_count < 上限）本身防重复续借与并发。
     *
     * @return true 表示更新成功（恰好影响 1 行）
     */
    boolean renew(int borrowId, int readerId, Date newDueDate, int maxRenewCount);

    /**
     * 还书事务：更新归还状态 + 回补库存（有等待预约则转为预约保留并通知队首）+ 写入罚金记录
     *
     * @param record      已设置 borrowId/readerId/bookId/returnDate 的记录
     * @param fineAmount  罚金金额，null 或 0 表示不生成罚金记录
     * @param fineReason  罚金原因（写入 fine.reason）
     * @return {@link #RETURN_FAIL} 失败；0 成功且无预约通知；>0 成功且已通知的预约ID
     */
    int returnBook(BorrowRecord record, BigDecimal fineAmount, String fineReason);

    /**
     * 借阅信用分奖励：成功借阅一册后 +1 分（每日累计上限 20 分）。
     * 事务内先统计读者当日已获借阅加分，未达上限则 credit_score+1 并写一条信用流水。
     *
     * @return 实际增加的信用分（0 表示当日已达上限，未加分）
     */
    int addBorrowCreditReward(int readerId, int bookId);

    /**
     * 统一信用分变动：credit_score 增减 + 写信用流水 + 自动联动冻结/解冻。
     * <p>规则：变动后信用分 &lt; {@link BorrowRule#FREEZE_THRESHOLD}（60）时自动冻结（status 1→0）；
     * 变动后信用分 &gt;= {@link BorrowRule#EXCELLENT_LEVEL}（90）且当前为冻结态时自动解冻（status 0→1）。
     * 已注销(status=2)的账号不做状态联动。全部操作在同一事务内，失败整体回滚。</p>
     *
     * @param readerId 读者ID
     * @param change   信用分变动值（正数为加分，负数为扣分）
     * @param reason   变动原因（写入 credit_log.reason）
     * @return true 表示成功；false 表示读者不存在或操作失败
     */
    boolean applyCreditChange(int readerId, int change, String reason);
}
