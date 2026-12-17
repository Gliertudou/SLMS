package com.gzlg.slms.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * JDBC 连接工具类
 * 统一管理数据库连接（MySQL 8.0 / 库名 SLMS）与资源关闭；
 * 所有 DAO 均通过 getConnection() 获取连接，连接建立后自动注入审计身份。
 */
public class DBUtil {

    // ==================== 数据库连接参数（与 db/SLMS.sql 保持一致） ====================
    // MySQL 8.0 JDBC 驱动类
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
    // 连接地址：本机 3306 端口 / SLMS 库；UTF-8 编码、东八区时区、关闭 SSL（本地开发环境）
    private static final String URL =
            "jdbc:mysql://localhost:3306/SLMS"
            + "?useUnicode=true&characterEncoding=utf8"
            + "&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true";
    // 数据库账号与密码（部署时可抽离到本地配置文件）
    private static final String USER = "root";
    private static final String PASSWORD = "807129";

    // 静态加载驱动（类加载时仅执行一次）
    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL 驱动加载失败：" + DRIVER, e);
        }
    }

    /**
     * 获取数据库连接（附带审计身份）
     * 每次新建连接后，把当前请求的操作者写入 MySQL 会话变量，
     * 触发器据此在 db_change_log 中记录 actor / actor_side。
     */
    public static Connection getConnection() throws SQLException {
        // 1. 通过 DriverManager 建立 MySQL 连接
        Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
        // 2. 把当前操作者写入会话变量，供 db_change_log 的审计触发器读取
        setAuditActor(conn);
        return conn;
    }

    /**
     * 把线程上下文中的操作者写入当前连接的 MySQL 会话变量。
     * @app_actor 形如 reader:R10001 / admin:admin，@app_side 为 reader / admin。
     */
    private static void setAuditActor(Connection conn) {
        String actor = AuditContext.getActor();
        if (actor == null) {
            return;
        }
        String side = AuditContext.getSide() == null ? "system" : AuditContext.getSide();
        try (PreparedStatement ps1 = conn.prepareStatement("SET @app_actor = ?");
             PreparedStatement ps2 = conn.prepareStatement("SET @app_side = ?")) {
            // 会话变量：@app_actor 记录操作者（reader:卡号 / admin:用户名），@app_side 记录来源端
            ps1.setString(1, actor);
            ps1.execute();
            ps2.setString(1, side);
            ps2.execute();
        } catch (SQLException e) {
            // 审计变量设置失败不影响主业务，触发器会回落为 system
            e.printStackTrace();
        }
    }

    /**
     * 关闭 ResultSet / Statement / Connection（查询用）
     * 依次关闭结果集、语句、连接，释放 JDBC 资源，避免连接泄漏。
     */
    public static void close(ResultSet rs, Statement stmt, Connection conn) {
        // 1. 关闭结果集
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        // 2. 关闭语句对象
        if (stmt != null) {
            try {
                stmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        // 3. 关闭数据库连接
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * 关闭 Statement / Connection（增删改用）
     */
    public static void close(Statement stmt, Connection conn) {
        close(null, stmt, conn);
    }
}
