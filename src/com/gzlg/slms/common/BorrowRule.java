package com.gzlg.slms.common;

/**
 * 借阅规则：信用档位、可借上限、借期常量
 * 说明：数据库无“最大可借数”字段，档位与额度均由 credit_score 推导，避免改动 A 的建表脚本。
 */
public final class BorrowRule {

    /** 可借阅的最低信用分，低于该值视为档位不足 */
    public static final int MIN_CREDIT = 60;

    /** 借期（天）：借出日期 + 30 天 = 应还日期 */
    public static final int LOAN_DAYS = 30;

    /** 续借次数上限（每次延长一个借期） */
    public static final int MAX_RENEW = 1;

    /** 每次续借延长的天数 */
    public static final int RENEW_DAYS = 30;

    /** 每次成功借阅一册奖励的信用分 */
    public static final int BORROW_CREDIT_REWARD = 1;

    /** 借阅奖励信用分每日累计上限 */
    public static final int DAILY_CREDIT_REWARD_MAX = 20;

    /** 每产生一笔罚金扣除的信用分 */
    public static final int FINE_CREDIT_PENALTY = 5;

    /** 信用分低于该值时自动冻结账号（停借） */
    public static final int FREEZE_THRESHOLD = 60;

    /** 信用分达到该值时自动解冻账号（与冻结阈值对称，消除"冻结后无法借书加分解冻"的死锁） */
    public static final int UNFREEZE_THRESHOLD = 60;

    private BorrowRule() {
    }

    /**
     * 信用档位名称
     */
    public static String levelName(int creditScore) {
        if (creditScore >= 90) {
            return "优秀";
        }
        if (creditScore >= 80) {
            return "良好";
        }
        if (creditScore >= MIN_CREDIT) {
            return "一般";
        }
        return "受限";
    }

    /**
     * 档位对应的最大可借本数，0 表示不可借
     */
    public static int maxBorrow(int creditScore) {
        if (creditScore >= 90) {
            return 5;
        }
        if (creditScore >= 80) {
            return 4;
        }
        if (creditScore >= MIN_CREDIT) {
            return 3;
        }
        return 0;
    }
}
