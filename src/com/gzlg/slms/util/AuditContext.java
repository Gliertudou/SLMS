package com.gzlg.slms.util;

/**
 * 审计上下文：保存当前请求的操作者身份（线程级）。
 *
 * 由 LoginFilter 在请求进入时写入，DBUtil.getConnection() 读取后以
 * SET @app_actor / SET @app_side 写入 MySQL 会话变量，
 * 供 db_change_log 的触发器记录“谁改的、从哪一端改的”。
 */
public final class AuditContext {

    /** 操作者：reader:卡号 或 admin:用户名 */
    private static final ThreadLocal<String> ACTOR = new ThreadLocal<String>();

    /** 来源端：reader / admin */
    private static final ThreadLocal<String> SIDE = new ThreadLocal<String>();

    private AuditContext() {
    }

    public static void set(String actor, String side) {
        ACTOR.set(actor);
        SIDE.set(side);
    }

    public static String getActor() {
        return ACTOR.get();
    }

    public static String getSide() {
        return SIDE.get();
    }

    public static void clear() {
        ACTOR.remove();
        SIDE.remove();
    }
}
