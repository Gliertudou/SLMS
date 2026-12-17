<div align="center">

# 广州理工学院图书馆借阅管理系统（SLMS）

**基于 JSP + Servlet + JavaBean + JDBC + DAO 的图书馆借阅管理系统**

![Java](https://img.shields.io/badge/Java-JDK%208-ED8B00?style=flat-square)
![Servlet](https://img.shields.io/badge/Servlet-4.0-6DB33F?style=flat-square)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat-square)
![Tomcat](https://img.shields.io/badge/Tomcat-9.0-F8DC75?style=flat-square)
![License](https://img.shields.io/badge/license-课程设计-blue?style=flat-square)

采用 MVC 分层架构，实现读者借阅、后台管理、评分评论、扫码支付与操作审计等完整业务。

</div>

---

## 目录

- [一、功能概览](#一功能概览)
- [二、技术栈](#二技术栈)
- [三、数据库设计](#三数据库设计)
- [四、项目结构](#四项目结构)
- [五、界面与交互设计](#五界面与交互设计)
- [六、部署运行](#六部署运行)
- [七、测试账号](#七测试账号)
- [八、完整功能测试账户](#八完整功能测试账户)
- [九、关键业务规则](#九关键业务规则)
- [十、模块实现说明](#十模块实现说明)
- [十一、数据一致性巡检 SQL](#十一数据一致性巡检-sql)
- [十二、已知事项](#十二已知事项)

---

## 一、功能概览

| 端 | 功能 |
|---|---|
| **读者端** | 注册 / **图形验证码登录** / 退出；首页借阅概览；图书检索与详情；借书、还书、续借；预约排队与取消；罚金查询与扫码缴纳、**罚金申诉**；信用分流水；星级评分与评论区；个人主页（修改姓名 / 邮箱 / 密码 / 学院） |
| **后台** | 管理员登录 / 退出；数据概览；读者管理；图书管理；借还柜台；预约队列；罚金管理；**申诉管理**；统计报表（表格 + 柱状图）；操作日志；**修改日志（触发器审计，字段级前后对比）**；管理员账号管理（仅超管） |
| **公共** | 产品落地页（文字探照灯效果 + **图书管理规则公告板**）；暗黑霓虹主题 + **亮色主题一键切换（橙红主色）**；响应式侧边栏（移动端底部 Dock）；操作日志审计；Session 30 分钟超时；**公告详情页（/notice?id=）** |

## 二、技术栈

| 层次 | 技术 |
|---|---|
| 前端 | HTML / CSS / JavaScript、JSP、EL、JSTL |
| 后端 | Servlet + JavaBean + JDBC + DAO（MVC 分层） |
| 数据库 | MySQL 8.0 |
| 运行环境 | Windows + JDK 8 + Tomcat 9.0 |
| 开发工具 | IDEA、Navicat |

> 依赖仅限 `mysql-connector-j`、`jstl`、`servlet-api`、`jsp-api`（后两者由 Tomcat 提供）。
> **未使用** Spring / Spring MVC / Spring Boot / MyBatis / Hibernate。

## 三、数据库设计

共 **11 张业务基表 + 1 张审计表 `db_change_log`**，全局 E-R 图见 [`ER图.png`](ER图.png)。[`db/SLMS.sql`](db/SLMS.sql) 为全量初始化脚本：执行一次即可重建数据库、表结构与种子数据，并同时创建 33 个审计触发器、5 个视图、4 个存储函数与 3 个存储过程（无需再执行其他 SQL 脚本）。

> 种子数据规模：管理员 5、读者 20、图书 80、借阅记录 60（17 在借 / 8 逾期 / 35 已还）、预约 10、罚金 14、罚金申诉 8、信用流水 23、操作日志 25、评论 180、公告 6。借阅记录与图书库存严格对账，CHECK 约束全部满足。

| 表 | 说明 | 关键约束 |
|---|---|---|
| `reader` | 读者 | `card_no`、`phone` 唯一；信用分默认 100；`college` 学院 |
| `admin` | 管理员 | `username` 唯一；`role` 区分超管 / 普通 |
| `book` | 图书 | `isbn` 唯一；`total_copies >= borrowed_count` |
| `borrow_record` | 借阅记录 | 状态 1 借出 / 2 已还 / 3 逾期未还 |
| `reservation` | 预约 | 同一读者同一 ISBN 仅 1 条有效预约 |
| `fine` | 罚金 | 状态 1 未缴 / 2 已缴 / 3 已免除 |
| `fine_appeal` | 罚金申诉 | 状态 0 待处理 / 1 通过 / 2 驳回 |
| `credit_log` | 信用日志 | 信用分变动流水 |
| `operation_log` | 操作日志 | 后台写操作审计 |
| `review` | 图书评论 | 评分 1-5 星 + 评论内容，一人一书一条 |
| `notice` | 图书管理公告 | 发布时间、置顶标志；首页展示，支持详情页 |
| `db_change_log` | 数据库修改审计 | 触发器写入：`table_name`、`operation`、`row_pk`、`old_data` / `new_data`（JSON）、`actor`、`actor_side`、`change_time(3)` |

### 数据库对象（均包含在 `db/SLMS.sql` 中）

| 类型 | 名称 | 说明 |
|---|---|---|
| 视图（5 个） | `v_reader_quota` | 读者信用档位、可借上限、已借册数、剩余额度与未缴罚金数 |
| 视图 | `v_book_stock` | 图书库存核对（总册数 = 已借出数 + 可借数 + 已通知预约保留本数） |
| 视图 | `v_overdue_borrow` | 当前逾期未还记录与预计阶梯罚金 |
| 视图 | `v_borrow_detail` | 借阅记录中文状态与逾期天数 |
| 视图 | `v_borrow_rank` | 图书借阅次数、平均评分与评论数汇总 |
| 存储函数（4 个） | `fn_borrow_quota`、`fn_credit_level`、`fn_overdue_days`、`fn_fine_amount` | 信用档位可借上限（5/4/3/0）、信用档位名称、自然日逾期天数、阶梯逾期罚金 |
| 存储过程（3 个） | `sp_register_reader`、`sp_borrow_book`、`sp_return_book` | 注册校验与插入；借书五步校验 + 条件扣库存 + 借阅记录 + 信用奖励；还书逾期罚金 + 库存回补/预约保留 + 信用扣分，均带事务与异常回滚 |
| 触发器（33 个） | `trg_<表名>_ai` / `_au` / `_ad` | 11 张业务基表 × INSERT/UPDATE/DELETE，整行前后值以 JSON 写入 `db_change_log`，记录 `actor`、`actor_side` 与毫秒级时间；操作者由连接会话变量 `@app_actor` / `@app_side` 注入 |

> 触发器 `actor` 为 `system` 表示未经应用连接注入（如直接执行 SQL 脚本或用 Navicat 修改）；后台“修改日志”页读取 `db_change_log` 并展示字段级前后对比。

## 四、项目结构

```text
SLMS/
├── ER图.png                          # 数据库全局 E-R 图
├── db/SLMS.sql                       # 全量初始化：12 张表 + 种子数据 + 33 个触发器 + 5 个视图 + 4 个存储函数 + 3 个存储过程
├── db/测试账户说明.md                  # 完整测试账户清单与场景速查
├── src/com/gzlg/slms/
│   ├── entity/                       # 实体 JavaBean（Book / Reader / Fine / Review / Notice ...）
│   ├── dao/ + dao/impl/              # 数据访问层（JDBC + PreparedStatement）
│   ├── service/ + service/impl/      # 业务逻辑层（规则校验集中于此）
│   ├── controller/reader|admin/      # Servlet 控制器
│   ├── filter/                       # 编码 / 登录 / 权限过滤器
│   ├── util/                         # DBUtil、PasswordUtil、OperationLogUtil、CaptchaUtil
│   └── common/                       # Result、BorrowRule、FineRule、分页与 VO
└── web/                              # Web 资源（JSP、CSS、二维码、WEB-INF）
```

## 五、界面与交互设计

整体遵循 **Modern Dark Neon（现代暗黑霓虹）** 设计语言：

- **色彩**：深空灰黑背景 `#161618` + 霓虹绿主色 `#9DFD00` + 青柠光辅助色
- **质感**：Glassmorphism 2.0 玻璃拟态（`blur(24px) saturate(180%)` + 内发光）
- **布局**：顶部悬浮胶囊导航 + 大圆角悬浮侧边栏；侧边栏默认收起为图标，悬停展开
- **动效**：`cubic-bezier(.2,.8,.2,1)` 缓动，卡片入场、悬停上浮、徽标光晕
- **响应式**：≤720px 时侧边栏自动变为底部悬浮 Dock
- **落地页**：`index.jsp` 产品介绍页，主标题采用「文字探照灯」效果（双层文字 + `clip-path` 圆形蒙版跟随鼠标）；**图书管理规则公告板**（6 条种子公告卡片 + 详情页 `/notice?id=`）
- **登录验证码**：读者登录页展示 4 位随机字符图形验证码（纯 Java Graphics2D 生成，无第三方依赖），点击刷新；后端一次性校验后立即清除 Session 中的验证码，防重放
- **亮色 / 暗色主题**：顶栏、登录 / 注册页与公告详情页均提供切换按钮；`js/theme.js` 在 `<head>` 同步应用偏好（localStorage `slms-theme`）避免首屏闪烁；亮色主题主色为橙红 `#E8471A`，玻璃拟态改为浅色磨砂
- **图书封面**：无图时按 `bookId` 轮换 6 套霓虹渐变 + 书名文字
- **可访问性**：`prefers-reduced-motion` 自动关闭位移动画

## 六、部署运行

| 步骤 | 操作 |
|---|---|
| 1. 建库 | 执行 `db/SLMS.sql`（一次性重建 `SLMS` 库、12 张表、种子数据、33 个触发器、5 个视图、4 个存储函数与 3 个存储过程；默认账号 `root / 807129`，可在 `DBUtil` 修改） |
| 2. 依赖 | `web/WEB-INF/lib/` 已包含 `mysql-connector-j-8.0.33.jar`、`jstl-1.2.jar` |
| 3. 配置 | IDEA 中配置 Tomcat 9.0，Deployment 指向本项目 Artifact |
| 4. 启动 | 启动 Tomcat，访问 `http://localhost:8080/SLMS_war_exploded/` |

> 根路径为落地页，读者登录入口 `/login`，管理员入口 `/admin/login`。

### 克隆后导入 IDEA（首次配置）

> 仓库已提交最小可移植的 IDEA 配置：`SLMS.iml` 以及 `.idea/` 中的模块、Web Facet、Artifact 和依赖库（路径均基于 `$PROJECT_DIR$`）。克隆后 IDEA 一般可直接识别，只需选择本机 JDK 1.8 并指定本机 Tomcat 9.0 安装目录；`workspace.xml` 与运行配置含本机绝对路径，故不提交。若 IDEA 未能自动识别，可按下表手动配置。

| 步骤 | 操作 |
|---|---|
| 1. 打开项目 | `File → Open` 选择项目根目录 |
| 2. 选择 SDK | `File → Project Structure → Project`，SDK 选 JDK 1.8 |
| 3. 建模块 | `Project Structure → Modules → + → New Module`（Java），Content Root 指向项目根目录，把 `src` 标记为 **Sources** |
| 4. 加依赖库 | `Modules → Dependencies → + → JARs or Directories`，选择 `web/WEB-INF/lib` 下 4 个 jar（servlet-api、jsp-api、jstl、mysql-connector-j） |
| 5. 建 Web Facet | `Project Structure → Facets → + → Web`，Deployment Descriptor 选 `web/WEB-INF/web.xml`，Web Resource Directory 选 `web` |
| 6. 建 Artifact | `Project Structure → Artifacts → + → Web Application: Exploded → From Modules`，选中该模块；确认 `WEB-INF/classes` 包含模块编译输出 |
| 7. 配置 Tomcat | `Run → Edit Configurations → + → Tomcat Server → Local`，选本机 Tomcat 9.0；`Deployment → + → Artifact` 选 `SLMS:war exploded`，Application context 填 `/SLMS_war_exploded` |
| 8. 启动访问 | 启动 Tomcat，访问 `http://localhost:8080/SLMS_war_exploded/` |

> 新增或修改 Servlet（含 `@WebServlet`）后需重启 Tomcat；仅修改 JSP / CSS / JS 时刷新页面即可生效。

## 七、测试账号

> 完整测试账户清单（含信用分档位、场景速查）见 [`db/测试账户说明.md`](db/测试账户说明.md)。

### 内置测试账户（推荐，免验证码）

| 角色 | 账号 | 密码 | 说明 |
|---|---|---|---|
| 读者端 | `test` | `test123` | **免图形验证码**、不走数据库（内存对象 `readerId=0`） |
| 管理后台 | `test` | `test123` | **免图形验证码**、超级管理员权限（内存对象 `adminId=0`） |

### 数据库账户（需图形验证码）

| 角色 | 账号 | 密码 | 说明 |
|---|---|---|---|
| 超级管理员 | `admin` / `superadmin` | `admin` | 全部后台功能 |
| 普通管理员 | `manager` / `librarian` | `admin` | 不含账号管理 |
| 禁用管理员 | `disabled` | `admin` | 用于测试禁用拦截 |
| 读者（20 个） | 卡号 `R10001`~`R10020` 或手机号 | `abc123` | 覆盖 6 学院、4 信用档位、停借状态 |

> 读者手机号 `13800000001` ~ `13800000020`（其中测试读者为 `13900000006`），密码均为 `abc123`。
> 管理员密码均为 `admin`。密码规则：6—16 位且同时含字母和数字，SHA-256 加密存储。

## 八、完整功能测试账户

> 读者 `13900000006 / abc123`（姓名：测试读者，信用分 90，可借上限 5 本），预置了覆盖全部读者功能的数据：

| 测试功能 | 预置场景 |
|---|---|
| 借阅 | 剩余 3 个借阅额度，可从检索页直接借书 |
| 续借 | 《设计模式》在借未逾期、未续借，可续借 1 次 |
| 还书 + 逾期罚金 | 《重构》逾期未还，还书自动生成阶梯罚金 |
| 预约排队 / 取消 | 《数据库原理》等待中（前面还有 1 人） |
| 预约取书 | 《代码大全》已通知，可取书（复本已在库保留） |
| 罚金缴纳 | 未缴 3.00 元（可测扫码支付）、已缴 2.00 元 |
| 信用流水 | 注册 +100、两笔罚金扣分各 -5，当前 90 |
| 评分评论 | 已评 5 星 / 4 星各一条，可重复提交验证更新 |
| 个人主页 | 可修改姓名、邮箱、密码 |

> 冻结 / 解冻测试读者：`R10011`（信用分 55，已冻结）、`R10020`（信用分 50，已冻结）。冻结读者登录后首页显示红色警示条，无法借书；管理员在「读者管理」中可手动冻结 / 解冻。信用分低于 60 自动冻结、恢复到 60 自动解冻的联动规则见上「关键业务规则」。

## 九、关键业务规则

- 读者卡号、手机号唯一；密码 6—16 位且同时含字母和数字；注册后信用分默认 100、状态正常。
- 密码使用 JDK 自带 `MessageDigest` 的 SHA-256 加密存储，无额外依赖。
- 超级管理员可见账号管理菜单；退出仅移除当前角色登录态（同一浏览器多角色互不影响）。
- 后台每个写操作均记录 `operation_log`。
- 注销读者须校验无在借图书、无未缴罚金。
- 图书 `total_copies >= borrowed_count`，`available_count >= 0`；有在借记录禁止删除；封面仅 jpg/png；下架图书不得借出与预约。
- 预约仅当可借数量为 0 时允许；还书时若存在等待预约，该复本转为「预约保留」并通知队首。
- 续借仅在未逾期、无有效预约、续借次数未达上限时允许。
- 借书校验顺序：**可用额度 → 信用档位 → 停借状态 → 该书可借数量 → 本人是否已借同一 ISBN 未还**。
- 借阅信用奖励：成功借阅每册 +1 信用分，每日累计上限 20 分，变动记录于信用流水。
- 罚金信用扣分：每产生一笔罚金（逾期 / 遗失损坏 / 手工登记）扣 5 信用分，变动记录于信用流水。
- 申诉回分：罚金申诉通过（罚金被免除）时，该罚金已扣的 5 分信用分自动退回并记录流水。
- 信用冻结与解冻：信用分低于 60 自动冻结（暂停借阅），信用分恢复到 60 及以上自动解冻；管理员也可在读者管理中手动冻结 / 解冻。
- 逾期罚金阶梯计费：逾期 1—7 天 0.20 元/天，8—14 天 0.50 元/天，15 天及以上 1.00 元/天，按天累加。
- 评分：1—5 星必填，同一读者对同一本书仅一条评论，重复提交则更新。

## 十、模块实现说明

### 1. 页面与路由总览

| 路径 | 控制器 | 视图 | 说明 |
|---|---|---|---|
| `/` | — | `index.jsp` | 产品落地页 + 公告板 |
| `/captcha`（GET） | CaptchaServlet | — | 图形验证码（PNG，写入 Session） |
| `/notice?id=`（GET） | NoticeServlet | `noticeDetail.jsp` | 公告详情页 + 右侧公告列表 |
| `/reader/home` | ReaderHomeServlet | `reader/index.jsp` | 首页：借阅概览 + 快捷入口 |
| `/reader/books` | BookSearchServlet | `reader/bookList.jsp` | 组合条件检索、仅看可借、每页 10 条 |
| `/reader/book?id=` | BookDetailServlet | `reader/bookDetail.jsp` | 详情 + 评分评论 + 借阅/预约 |
| `/reader/review`（POST） | ReviewServlet | 重定向回详情 | 提交 / 更新星级评分与评论 |
| `/reader/borrow`（POST） | BorrowServlet | 重定向回详情 | 借书（五步校验） |
| `/reader/myborrows` | MyBorrowServlet | `reader/myBorrows.jsp` | 仅本人记录、逾期与罚金 |
| `/reader/return`、`/reader/renew`（POST） | ReturnServlet / RenewServlet | 重定向回我的借阅 | 还书 / 续借 |
| `/reader/reservation`（GET/POST） | ReservationServlet | `reader/myReservations.jsp` | 预约列表、创建、取消 |
| `/reader/fine`（GET/POST） | FineServlet | `reader/myFines.jsp` | 罚金列表、扫码支付 |
| `/reader/appeal`（GET/POST） | FineAppealServlet | `reader/myAppeals.jsp` | 罚金申诉提交与查看 |
| `/reader/credit` | CreditServlet | `reader/myCredit.jsp` | 信用分额度与流水 |
| `/reader/profile`（GET/POST） | ProfileServlet | `reader/profile.jsp` | 个人主页：姓名 / 邮箱 / 密码 |
| `/admin/home` | AdminHomeServlet | `admin/index.jsp` | 后台数据概览 + 快捷入口 |
| `/admin/bookManage` | BookManageServlet | `admin/bookManage.jsp` | 图书 CRUD、上下架、藏量调整 |
| `/admin/readerManage` | ReaderManageServlet | `admin/readerManage.jsp` | 读者组合查询、冻结 / 解冻 / 注销 |
| `/admin/counter` | CounterServlet | `admin/counter.jsp` | 柜台代借、代还、遗失赔偿 |
| `/admin/reservationQueue` | ReservationQueueServlet | `admin/reservationQueue.jsp` | 预约队列查看、到书通知 |
| `/admin/fineManage` | FineManageServlet | `admin/fineManage.jsp` | 罚金登记与标记缴纳 |
| `/admin/appealManage` | AppealManageServlet | `admin/appealManage.jsp` | 罚金申诉处理（通过免除 / 驳回） |
| `/admin/statistics` | StatisticsServlet | `admin/statistics.jsp` / `statisticsChart.jsp` | 统计报表与柱状图 |
| `/admin/operationLog` | OperationLogServlet | `admin/operationLog.jsp` | 操作日志分页查询 |
| `/admin/changeLog` | ChangeLogServlet | `admin/changeLog.jsp` | 修改日志（db_change_log）：按表 / 操作类型 / 来源端 / 操作者筛选，字段级前后对比 |
| `/admin/adminManage` | AdminManageServlet | `admin/adminManage.jsp` | 管理员账号管理（仅超管） |

> `/reader/*` 由 `LoginFilter` 保护，`/admin/*` 由 `AdminFilter` 保护；写操作统一 POST + 重定向（PRG），配合 Session 一次性提示避免刷新重复提交。

### 2. 代码结构

| 层 | 关键类 | 职责 |
|---|---|---|
| common | `PageBean`、`BorrowRule`、`FineRule`、`BorrowQuota`、`BorrowItem`、`Overview` | 分页、借阅 / 罚金规则、额度快照、统计 VO |
| dao | `BookDao`、`BorrowDao`、`ReaderDao`、`ReaderCreditDao`、`ReservationDao`、`ReservationQueueDao`、`FineDao`、`FineAppealDao`、`CreditLogDao`、`StatisticsDao`、`ReviewDao`、`NoticeDao`、`AdminDao`、`OperationLogDao`、`CounterDao` | JDBC 数据访问 |
| service | `BookService`、`BorrowService`、`ReaderService`、`ReservationService`、`ReservationQueueService`、`FineService`、`FineAppealService`、`CreditService`、`StatisticsService`、`ReviewService`、`NoticeService`、`AdminService`、`CounterService` | 业务规则与事务 |
| controller | `controller/reader/*`、`controller/admin/*` | Servlet 路由与转发 |

### 3. 借阅核心实现

**可用额度不落库**：额度由规则实时推导，避免冗余字段与信用分不同步：

```text
档位上限：信用分 ≥90 → 5 本；80—89 → 4 本；60—79 → 3 本；<60 → 0 本（不可借）
可用额度 = 档位上限 − 未还记录数（borrow_record.status IN (1,3)）
```

- **借书**：额度 → 档位 → 停借 → 该书可借数 → 同 ISBN 未还，五步校验；通过后单事务完成 `borrowed_count+1`、`available_count-1`、插入记录（借期 30 天）。库存更新带 `available_count > 0` 条件，防并发超借。
- **还书**：按自然日计算逾期并生成未缴 `fine`；同一 `borrow_id` 不重复生成。回补库存时若存在等待预约，则该复本转为预约保留并通知队首。
- **续借**：未逾期、无有效预约、续借次数 < 1；在原到期日基础上延长 30 天。更新条件带 `renew_count < ?`，防并发重复续借。
- **库存不变量**：`total_copies = borrowed_count + available_count + 预约保留本数（reservation.status IN (1,2)）`
- **检索安全**：动态 SQL 仅拼条件骨架，取值全部走 `PreparedStatement`；对 `%`、`_`、`\` 转义；页面回显统一 `fn:escapeXml`。

### 4. 对外接口约定

| 接口 | 说明 |
|---|---|
| `BorrowService.borrow(readerId, bookId)` | 借书（五步校验，单事务） |
| `BorrowService.borrowForReserved(readerId, bookId)` | 预约取书（要求本人预约状态「已通知」） |
| `BorrowService.returnBook(readerId, borrowId)` | 读者还书（校验归属） |
| `BorrowService.returnByBorrowId(borrowId)` | 柜台代还（不校验归属） |
| `BorrowService.renew(readerId, borrowId)` | 续借 |
| `BorrowService.quota(readerId)` | 额度快照 |
| `ReservationService.reserve / cancel` | 预约 / 取消预约 |
| `FineService.pay(readerId, fineId)` | 缴纳本人未缴罚金 |
| `CounterService.borrow / returnBook / reportLoss` | 柜台代借、代还、遗失赔偿 |
| `ReviewService.submit(bookId, readerId, rating, content)` | 提交 / 更新书评 |
| `NoticeService.listAll()` / `findById(id)` | 公告列表 / 公告详情 |

> 约定：实现类无状态、不依赖 Session、写操作已在内部完成事务提交，调用方不要重复包事务；返回统一为 `Result`（success / msg / data）。

### 5. 扩展功能实现

| 功能 | 实现要点 |
|---|---|
| 星级评分与评论 | `review` 表 + `ReviewDao`/`ReviewService`；一人一书一条，重复提交更新；`clip-path` 星级展示、纯 CSS 五星选择 |
| 图书管理规则公告 | `notice` 表 + `NoticeDao`/`NoticeService`；首页公告板卡片网格（最多展示置顶 + 按时间倒序）、独立详情页 `/notice?id=`（左侧文章 + 右侧公告列表侧栏，当前项高亮）；JSP `<jsp:useBean>` 兜底避免 Tomcat 实例陈旧导致的属性丢失 |
| 图形验证码（读者登录） | `CaptchaUtil`（纯 `Graphics2D` 生成 4 位随机字符，无 0/1/I/O 易混淆字符；深灰背景 + 霓虹绿文字 + 干扰线和噪点）+ `CaptchaServlet` GET `/captcha` 写 Session key `"captcha"` 并禁用缓存；`LoginServlet` doPost 先校验验证码（忽略大小写、trim），正确后 `session.removeAttribute("captcha")` 一次性清除防重放；内置测试账户 `test` 免验证码 |
| 账号冻结提示 | 读者首页 `reader/index.jsp` 在 `reader.status == 0` 时于顶部渲染红色警示条（`position: sticky` 吸顶、图标脉冲动画）；`ReaderHomeServlet` 每次访问用 `ReaderService.getById()` 回库刷新 Session 中的读者状态，管理员冻结 / 解冻后刷新即可生效，无需重新登录 |
| 扫码支付（模拟） | 罚金弹窗内展示二维码 + 「已完成支付」按钮，提交后走原 `FineService.pay`，非真实支付 |
| 罚金申诉 | `fine_appeal` 表 + `FineAppealDao`/`FineAppealService`；读者对未缴罚金提交申诉（同一罚金仅允许一条待处理申诉），管理员处理：通过则罚金状态置为「已免除(3)」、驳回则维持未缴；处理意见全程留痕，通过/驳回均写操作日志 |
| 个人主页 | `ProfileServlet` 提供资料与密码修改；姓名 ≤50 字、邮箱格式校验、新密码 6—16 位含字母数字且两次一致；修改后同步 Session |
| 首页数据概览 | `StatisticsDao.overview()` 单条聚合 SQL：在架图书、注册读者、在借册数、待处理预约、未缴罚金 |
| 落地页文字探照灯 | 双层完全重叠文字，底层绿色固定，上层浅色 + 深色圆底由 `clip-path: circle()` 裁切，JS `requestAnimationFrame` 缓动跟随鼠标 |

## 十一、数据一致性巡检 SQL

```sql
-- 库存不变量：total = borrowed + available + 已通知预约保留本数（status=2）
-- 注：「等待中(status=1)」预约仅为排队，不占用复本，不计入不变量
SELECT b.book_id, b.total_copies, b.borrowed_count, b.available_count,
       (SELECT COUNT(*) FROM borrow_record r WHERE r.book_id = b.book_id AND r.status IN (1,3)) AS active_borrow,
       (SELECT COUNT(*) FROM reservation s WHERE s.book_id = b.book_id AND s.status = 2)  AS notified_reserved,
       CASE WHEN b.total_copies = b.borrowed_count + b.available_count
                 + (SELECT COUNT(*) FROM reservation s WHERE s.book_id = b.book_id AND s.status = 2)
            THEN 'OK' ELSE 'MISMATCH' END AS invariant
FROM book b ORDER BY b.book_id;
```

> 也可直接查询库存核对视图：`SELECT * FROM v_book_stock WHERE stock_check = '不一致';`，正常情况下应返回 0 行。

## 十二、已知事项

- 内置测试账户 `test / test123` 为内存对象（`readerId = 0`），适合界面浏览；借阅、还书、预约、评论等需要真实记录的功能请使用数据库账号。
- `DBUtil` 中数据库账号密码为明文，实际部署时建议抽离为本地配置。
- 罚金缴纳为模拟流程，不接真实支付，缴纳后不自动恢复停借状态。
- 信用分变动已全部落库：成功借阅每册 +1（每日上限 20 分）；每产生一笔罚金扣 5 分（含逾期还书、遗失赔偿、手工登记），信用分低于 60 自动冻结、恢复至 60 及以上自动解冻；罚金申诉通过（罚金免除）时回补 5 分，均写入 `credit_log`。
- 种子数据中「等待中(status=1)」的预约仅表示排队等待，不占用复本；仅「已通知(status=2)」的预约对应一个已保留复本（体现为 `available_count` 相应减少）。
- `db_change_log` 由 33 个触发器持续累计写入，长期运行后建议按 `change_time` 归档或清理；直接执行 SQL 或使用 Navicat 等工具修改数据时，操作者记为 `system`。
- 视图 `v_reader_quota`、`v_overdue_borrow` 等依赖 `CURDATE()` 计算逾期天数与罚金，结果随查询日期变化；历史统计应以 `borrow_record`、`fine` 中的落库时间为准。
