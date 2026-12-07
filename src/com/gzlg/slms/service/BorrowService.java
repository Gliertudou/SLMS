package com.gzlg.slms.service;

import com.gzlg.slms.common.BorrowItem;
import com.gzlg.slms.common.BorrowQuota;
import com.gzlg.slms.common.PageBean;
import com.gzlg.slms.common.Result;

/**
 * 借阅业务统一接口（组员B）
 *
 * <p>对外契约（组员C 柜台代借代还、组员D 预约/罚金 共用）：</p>
 * <ul>
 *   <li>实现类无状态，可每次 new 一个使用（内部 DAO 均短连接），无需单例管理；</li>
 *   <li>全部方法以 readerId 定位读者，<b>不依赖 HttpSession</b>；</li>
 *   <li>返回值统一为 {@link Result}：success 表示业务是否通过，msg 为可直接展示给用户的中文说明，
 *       data 类型见各方法注释；查询类方法直接返回对象/分页对象；</li>
 *   <li>写操作均在单个数据库连接内完成并手动提交/回滚，调用方不要再包事务；</li>
 *   <li>失败原因已包含「【额度不足】/【账号停借】/【无可借复本】/【重复借阅】」等前缀，前端可直接提示。</li>
 * </ul>
 *
 * <p>数据库约定（与组员D 对接）：预约 status 1=等待 / 2=已通知 / 3=已取消 / 4=已完成；
 * 罚金 status 1=未缴 / 2=已缴。还书时若有等待预约，该复本转为「预约保留」
 * （available_count 不增加），预约取书请调用 {@link #borrowForReserved(int, int)}。</p>
 */
public interface BorrowService {

    /** 我的借阅每页条数 */
    int PAGE_SIZE = 10;

    /**
     * 借书（读者自助与柜台代借共用）
     * 五步校验：可用额度 → 信用档位 → 停借状态 → 该书可借数量 → 本人是否已借同一 ISBN 未还。
     * 通过后在同一事务内：borrowed_count+1、available_count-1、新增借阅记录（借期 30 天）。
     *
     * @return 成功时 data 为 {@code BorrowRecord}（含 borrowId、dueDate、bookTitle、isbn、readerName）
     */
    Result borrow(int readerId, int bookId);

    /**
     * 预约取书（与组员D 的预约模块对接：队首读者来取被保留的复本）
     * 前置：读者本人对该书存在<b>已通知</b>的预约（status=2，说明还书时该复本已转为预约保留），
     * 且通过额度/档位/停借/上架/重复借阅校验。
     * 通过后在同一事务内：预约 status→4 已完成、borrowed_count+1（保留本不在 available_count 中，故不扣可借数）、
     * 新增借阅记录。
     *
     * @return 成功时 data 为 {@code BorrowRecord}
     */
    Result borrowForReserved(int readerId, int bookId);

    /**
     * 读者当前额度快照（信用档位、档位上限、在借数、剩余可借），读者不存在返回 null
     */
    BorrowQuota quota(int readerId);

    /**
     * 我的借阅分页（仅本人记录，未归还排前；每行含逾期天数、罚金、是否可续借）
     * 柜台也可用同一方法展示某读者的借阅列表（传入该读者的 readerId）。
     */
    PageBean<BorrowItem> pageMyBorrows(int readerId, int pageNo);

    /**
     * 还书（读者自助，校验记录归属：只能还本人记录）
     * 逾期按阶梯罚金生成 fine 记录（未缴），回补库存；若该书存在等待预约，
     * 该复本转为预约保留（不增加可借数）并通知队首（reservation.status=2 + notify_time）。
     *
     * @return 成功时 msg 为还书结果（含逾期天数、罚金、是否已通知预约读者）
     */
    Result returnBook(int readerId, int borrowId);

    /**
     * 还书（柜台代还，<b>不校验读者归属</b>，仅限后台管理端在已登录管理员场景下调用）
     * 业务处理与 {@link #returnBook(int, int)} 完全一致。
     */
    Result returnByBorrowId(int borrowId);

    /**
     * 续借（读者自助与柜台代续借共用）
     * 校验：记录归属 → 未归还 → 未逾期 → 续借次数未达上限（1 次）→ 无有效预约（等待/已通知）。
     * 通过后在原到期日基础上延长 30 天，renew_count+1。
     *
     * @return 成功时 msg 回显新到期日
     */
    Result renew(int readerId, int borrowId);
}
