package com.gzlg.slms.common;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Calendar;
import java.util.Date;

/**
 * 逾期罚金规则（阶梯计费）
 * 逾期 1-7 天：0.20 元/天；8-14 天：0.50 元/天；15 天及以上：1.00 元/天（按天累加）
 * 例：逾期 10 天 = 7×0.2 + 3×0.5 = 2.90 元
 */
public final class FineRule {

    public static final BigDecimal RATE_TIER1 = new BigDecimal("0.20");
    public static final BigDecimal RATE_TIER2 = new BigDecimal("0.50");
    public static final BigDecimal RATE_TIER3 = new BigDecimal("1.00");

    /** 第一档截止天 */
    public static final int TIER1_END = 7;
    /** 第二档截止天 */
    public static final int TIER2_END = 14;

    private static final long ONE_DAY_MS = 24L * 60 * 60 * 1000;

    private FineRule() {
    }

    /**
     * 逾期天数：按自然日相减，未逾期返回 0
     *
     * @param dueDate    应还日期
     * @param actualDate 实际归还日期（未还时传当前时间）
     */
    public static int overdueDays(Date dueDate, Date actualDate) {
        if (dueDate == null || actualDate == null) {
            return 0;
        }
        long diff = dayStart(actualDate) - dayStart(dueDate);
        if (diff <= 0) {
            return 0;
        }
        return (int) (diff / ONE_DAY_MS);
    }

    /**
     * 阶梯罚金金额，保留两位小数
     */
    public static BigDecimal amount(int overdueDays) {
        BigDecimal total = BigDecimal.ZERO;
        for (int day = 1; day <= overdueDays; day++) {
            if (day <= TIER1_END) {
                total = total.add(RATE_TIER1);
            } else if (day <= TIER2_END) {
                total = total.add(RATE_TIER2);
            } else {
                total = total.add(RATE_TIER3);
            }
        }
        return total.setScale(2, RoundingMode.HALF_UP);
    }

    /**
     * 规则文字说明（写入 fine.reason，便于读者看懂金额来源）
     */
    public static String desc() {
        return "逾期1-7天0.2元/天，8-14天0.5元/天，15天及以上1元/天";
    }

    private static long dayStart(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 0);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        return cal.getTimeInMillis();
    }
}
