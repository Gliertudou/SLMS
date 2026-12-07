# 广州理工学院图书馆借阅管理系统（SLMS）

基于 JSP + Servlet + JavaBean + JDBC + DAO 的图书馆借阅管理系统，采用 MVC 分层架构，实现读者借阅、后台管理与操作审计等核心业务。

## 一、技术栈

| 层次 | 技术 |
|---|---|
| 前端 | HTML / CSS / JavaScript、JSP、EL、JSTL |
| 后端 | Servlet + JavaBean + JDBC + DAO（MVC 分层） |
| 数据库 | MySQL 8.0 |
| 运行环境 | Windows + JDK 8 + Tomcat 9.0 |
| 开发工具 | IDEA、Navicat |

依赖仅限：`mysql-connector-j`、`jstl`、`servlet-api`、`jsp-api`（后两者由 Tomcat 提供）。未使用 Spring / Spring MVC / Spring Boot / MyBatis / Hibernate。

## 二、功能模块

- 读者端：注册、登录、退出；图书检索与借阅、还书、续借、预约；个人中心（我的借阅、罚金、信用记录）。
- 后台：管理员登录、退出；读者管理、图书管理、借阅管理、罚金管理；管理员账号管理（仅超级管理员）；操作日志审计。

## 三、数据库设计（8 张表）

| 表 | 说明 | 关键约束 |
|---|---|---|
| reader | 读者 | card_no、phone 唯一；信用分默认 100 |
| admin | 管理员 | username 唯一；role 区分超管/普通 |
| book | 图书 | isbn 唯一；total_copies >= borrowed_count |
| borrow_record | 借阅记录 | 状态 借出/已还/逾期 |
| reservation | 预约 | 同一读者同一 ISBN 仅 1 条有效预约 |
| fine | 罚金 | 未缴/已缴 |
| credit_log | 信用日志 | 信用分变动流水 |
| operation_log | 操作日志 | 后台写操作审计 |

## 四、项目结构

```
SLMS/
├── db/SLMS.sql                    # 建库建表 + 测试数据
├── src/com/gzlg/slms/
│   ├── entity/                    # 实体 JavaBean
│   ├── dao/ + dao/impl/           # 数据访问层
│   ├── service/ + service/impl/   # 业务逻辑层
│   ├── controller/reader|admin/   # Servlet 控制器
│   ├── filter/                    # 编码/登录/权限过滤器
│   ├── util/                      # DBUtil、密码、操作日志工具
│   └── common/                    # Result、常量等
└── web/                           # Web 资源（JSP、静态资源、WEB-INF）
```

## 五、部署运行

1. 建库：在 Navicat 或命令行执行 `db/SLMS.sql`（数据库 SLMS，用户 root / 807129）。
2. 依赖：`web/WEB-INF/lib/` 下已包含 `mysql-connector-j-8.0.33.jar` 与 `jstl-1.2.jar`。
3. 在 IDEA 中配置 Tomcat 9.0，Deployment 指向本项目 Artifact。
4. 启动 Tomcat，访问 `http://localhost:8080/`。

## 六、测试账号

| 角色 | 账号 | 密码 |
|---|---|---|
| 超级管理员 | admin | admin123 |
| 普通管理员 | manager | manager123 |
| 读者 | 13800000001（卡号 R10001） | abc123 |

其余读者手机号 13800000002 ~ 13800000005，密码均为 abc123。

## 七、关键业务规则

- 读者卡号、手机号唯一；密码 6—16 位且同时含字母和数字；注册后信用分默认 100、状态正常。
- 密码使用 JDK 自带 MessageDigest 的 SHA-256 加密存储，无额外依赖。
- 超级管理员可见账号管理菜单；退出销毁 Session；Session 30 分钟无操作超时。
- 后台每个写操作必须记录 operation_log。
- 删除读者须校验无在借图书、无未缴罚金。
- 图书 total_copies >= borrowed_count，available_count >= 0；有在借记录禁止删除；封面仅 jpg/png；下架图书不得借出与预约。
- 预约仅当可借数量为 0 时允许；还书时若存在等待预约，可借数量置为预约保留并通知队首。
- 续借仅在未逾期、无有效预约、续借次数未达上限时允许。
- 借书校验顺序：可用额度 → 信用档位 → 停借状态 → 该书可借数量 → 本人是否已借同一 ISBN 未还。
