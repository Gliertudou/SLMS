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
- 逾期罚金阶梯计费：逾期 1—7 天 0.20 元/天，8—14 天 0.50 元/天，15 天及以上 1.00 元/天，按天累加。

## 八、读者借阅模块实现说明（组员B）

### 1. 页面与路由

| 路径 | 控制器 | 视图 | 说明 |
|---|---|---|---|
| `/reader/books` | BookSearchServlet | `reader/bookList.jsp` | 组合条件检索、仅看可借、每页 10 条 |
| `/reader/book?id=` | BookDetailServlet | `reader/bookDetail.jsp` | 详情：封面、书目、总藏/可借/在借、额度 |
| `/reader/borrow`（POST） | BorrowServlet | 重定向回详情 | 借书，五步校验 |
| `/reader/myborrows` | MyBorrowServlet | `reader/myBorrows.jsp` | 仅本人记录、逾期与罚金 |
| `/reader/return`（POST） | ReturnServlet | 重定向回我的借阅 | 还书 |
| `/reader/renew`（POST） | RenewServlet | 重定向回我的借阅 | 续借 |

以上路径均在 `LoginFilter` 保护的 `/reader/*` 下；写操作统一 POST + 重定向（PRG），并配合 Session 一次性提示避免刷新重复提交。

### 2. 代码结构

| 类 | 职责 |
|---|---|
| `common/PageBean` | 通用分页对象，页码纠偏（0/负数/超页/非数字） |
| `common/BorrowRule` | 借阅规则：信用档位、档位上限、借期、续借上限 |
| `common/FineRule` | 逾期天数（自然日）与阶梯罚金计算 |
| `common/BorrowQuota`、`BorrowItem` | 额度快照、借阅列表行数据（含逾期天数/罚金/可否续借） |
| `dao/BookDao` | 检索、计数、分类、按主键查询 |
| `dao/BorrowDao` | 借书/还书/续借事务，预约保留与罚金写入 |
| `dao/ReaderCreditDao` | 取读者最新信用分与状态（不改动 A 的 ReaderDao） |
| `service/BookService`、`BorrowService` | 检索与借阅业务，规则判断集中在此 |

### 3. 关键业务实现

**可用额度不落库**：数据库无「可借上限」字段，额度由规则实时推导，避免冗余字段与信用分不同步：

```
档位上限：信用分 ≥90 → 5 本；80—89 → 4 本；60—79 → 3 本；<60 → 0 本（不可借）
可用额度 = 档位上限 − 未还记录数（borrow_record.status IN (1,3)）
```

**借书五步校验**：额度 → 档位 → 停借 → 该书可借数 → 同 ISBN 未还；通过后单事务完成 `borrowed_count+1`、`available_count-1`、插入借阅记录（借期 30 天）。库存更新带 `available_count > 0` 条件，防止并发超借。

**还书**：按自然日计算逾期，生成 `fine`（未缴）记录；若同一 `borrow_id` 已有罚金则不重复生成；回补库存，若该书存在等待预约则该复本转为「预约保留」（不增加可借数）并通知队首（`reservation.status=2` + `notify_time`）。

**库存不变量**：`total_copies = borrowed_count + available_count + 预约保留本数（reservation.status IN (1,2)）`。

**续借**：未逾期、无有效预约（等待/已通知）、续借次数 < 1、状态为借出中；在原到期日基础上延长 30 天并回显新到期日。更新使用 `WHERE renew_count < ?` 条件，防止重复点击并发续借。

**检索安全**：动态 SQL 只拼条件骨架，取值全部走 `PreparedStatement`；对 `%`、`_`、`\` 转义，避免通配符导致全表扫描；页面回显统一 `fn:escapeXml`。

### 4. 对外接口 `BorrowService`（供柜台代借代还与预约模块复用）

| 方法 | 说明 |
|---|---|
| `borrow(readerId, bookId)` | 借书（五步校验，单事务） |
| `borrowForReserved(readerId, bookId)` | 预约取书（要求本人预约状态为「已通知」；预约置已完成，只增加在借数） |
| `returnBook(readerId, borrowId)` | 读者还书（校验记录归属） |
| `returnByBorrowId(borrowId)` | 柜台代还（不校验归属，仅限后台 `/admin/*` 调用） |
| `renew(readerId, borrowId)` | 续借 |
| `quota(readerId)` | 额度快照 |
| `pageMyBorrows(readerId, pageNo)` | 某读者借阅记录分页 |

约定：实现类无状态、不依赖 Session、写操作已在内部完成事务提交，调用方不要重复包事务；返回统一为 `Result`（success / msg / data）。

### 5. 数据一致性巡检 SQL

```sql
SELECT b.book_id, b.total_copies, b.borrowed_count, b.available_count,
       (SELECT COUNT(*) FROM borrow_record r WHERE r.book_id = b.book_id AND r.status IN (1,3)) AS active_borrow,
       (SELECT COUNT(*) FROM reservation s WHERE s.book_id = b.book_id AND s.status IN (1,2))  AS reserved,
       CASE WHEN b.total_copies = b.borrowed_count + b.available_count
                 + (SELECT COUNT(*) FROM reservation s WHERE s.book_id = b.book_id AND s.status IN (1,2))
            THEN 'OK' ELSE 'MISMATCH' END AS invariant
FROM book b ORDER BY b.book_id;
```

### 6. 已知事项

- 初始数据中 `reservation#1`（预约 book_id=2）为「等待」，但 book2 库存 `3 = 3 + 0`，无对应保留本，巡检会报 `MISMATCH`；保留本在还书时才产生，建议修正种子数据（修改该预约初始状态或 book2 初始在借数）。未改动组长的建表脚本。
- `DBUtil` 中数据库账号密码为明文，且 `.idea/`、`SLMS.iml` 曾被加入版本控制；建议后续抽离本地配置并由组长统一处理 `.gitignore`。
- 预约取书暂无页面入口，由组员D 的预约模块调用 `BorrowService.borrowForReserved`。

## 九、后台管理模块实现说明（组员C）

### 1. 页面与路由

| 路径 | 控制器 | 视图 | 说明 |
|---|---|---|---|
| `/admin/bookManage` | BookManageServlet | `admin/bookManage.jsp` | 图书 CRUD、上下架、封面上传、藏量/遗失/损坏 |
| `/admin/readerManage` | ReaderManageServlet | `admin/readerManage.jsp` | 读者组合查询、冻结/解冻、注销 |
| `/admin/counter` | CounterServlet | `admin/counter.jsp` | 借还柜台：凭卡号代借、凭ISBN代还、遗失赔偿 |
| `/admin/reservationQueue` | ReservationQueueServlet | `admin/reservationQueue.jsp` | 按ISBN查看等待队列、标记到书通知 |

以上均在 `AdminFilter` 保护的 `/admin/*` 下；写操作统一 POST + 重定向（PRG）。

### 2. 代码结构

| 类 | 职责 |
|---|---|
| `dao/BookDao`、`service/BookService` | 图书 CRUD 与检索（与组员B统一合并为同一套，`findById` 共用） |
| `dao/ReaderDao`、`service/ReaderService` | 读者组合查询、状态流转、注销校验（扩展组长的 Reader 公共类） |
| `dao/CounterDao`、`service/CounterService` | 柜台特有：按 ISBN 查在借记录、遗失赔偿事务 |
| `dao/ReservationQueueDao`、`service/ReservationQueueService` | 预约队列查询、到书通知 |

### 3. 关键业务实现

- **图书管理**：新增/修改/删除/上下架；封面仅 jpg/png，UUID 重命名避免路径穿越；删除前校验无在借记录；修改时校验 `total_copies >= borrowed_count` 并重算可借数。
- **藏量与状态**：增加藏量、遗失登记、损坏报损，均同步调整 `total_copies` 与 `available_count`，可借数不为负；核减到 0 库存自动下架。
- **读者管理**：卡号/姓名/学院组合模糊查询；冻结（停借 0）/解冻（正常 1）；注销采用软删除（status=2），校验无在借、无未缴罚金并提示具体原因。
- **借还柜台**：代借调用 `BorrowService.borrow`、代还调用 `BorrowService.returnByBorrowId`（复用 B 的借还规则）；遗失赔偿由管理员录入金额，单事务完成「关闭记录 + 核减库存（total、borrowed 各 −1，可借不变）+ 写入赔偿罚金」。
- **预约队列**：按 ISBN 查询等待队列（status=1）并按预约时间排序；标记到书通知置 status=2 并写 notify_time。
- **操作日志**：后台所有写操作均调用 `OperationLogUtil.log()`。

### 4. 对外接口约定

| 接口 | 说明 |
|---|---|
| `CounterService.borrow(cardNo, isbn)` | 柜台代借（解析卡号/ISBN 后委托 `BorrowService.borrow`） |
| `CounterService.returnBook(borrowId)` | 柜台代还（委托 `BorrowService.returnByBorrowId`） |
| `CounterService.reportLoss(borrowId, amount)` | 遗失赔偿（赔偿金额由管理员录入） |
| `ReservationQueueService.getQueue(isbn)` | 按 ISBN 查等待队列 |
| `ReservationQueueService.notify(reservationId)` | 标记到书通知 |

约定：`ReservationQueue*` 命名与组员D 未来的 `ReservationService`（读者端预约创建/取消）职责分离，避免类名冲突；预约的创建/取消仍由 D 模块负责，C 只做后台队列查看与到书通知。

### 5. 数据库变更

- `sql/updates/001_add_reader_college.sql`：`reader` 表新增 `college` 列（用于读者组合查询），部署前需执行并同步组长。

## 十、读者预约/罚金/信用分/统计模块实现说明（组员D）

### 1. 页面与路由

| 路径 | 控制器 | 视图 | 说明 |
|---|---|---|---|
| `/reader/reservation`（GET/POST） | ReservationServlet | `reader/myReservations.jsp` | 我的预约列表、创建预约（action=reserve）、取消预约（action=cancel） |
| `/reader/fine`（GET/POST） | FineServlet | `reader/myFines.jsp` | 我的罚金列表、缴纳（action=pay） |
| `/reader/credit` | CreditServlet | `reader/myCredit.jsp` | 信用分额度概览与变更流水 |
| `/admin/statistics` | StatisticsServlet | `admin/statistics.jsp` | 统计报表表格视图（type=chart 切换柱状图） |
| `/admin/statistics?type=chart` | StatisticsServlet | `admin/statisticsChart.jsp` | 纯 HTML/CSS/JS 柱状图 |

读者端均在 `LoginFilter` 保护下；后台统计在 `AdminFilter` 保护下；写操作统一 POST + 重定向（PRG）。

### 2. 代码结构

| 类 | 职责 |
|---|---|
| `dao/ReservationDao`、`service/ReservationService` | 读者端预约创建/取消、排队位置（与 C 的 `ReservationQueueDao` 职责分离） |
| `dao/FineDao`、`service/FineService` | 本人罚金查询与模拟缴纳 |
| `dao/CreditLogDao`、`service/CreditService` | 本人信用分变更流水 |
| `dao/StatisticsDao`、`service/StatisticsService` | 借阅排行/逾期清单/按日借还量/藏量对比 |
| `common/BorrowRank`、`OverdueItem`、`DailyStat` | 统计 VO |

### 3. 关键业务实现

- **预约**：仅当该书 `available_count=0` 时允许；同一读者同一 ISBN 同时仅 1 条有效预约（status=1/2）。排队位置「前面还有几人」由实时 SQL 自连接计算、不落库，取消后自动前移。
- **取消预约**：仅「等待中(status=1)」可取消，置 status=3；条件更新带 reader_id 防越权。
- **罚金**：本人罚金列表与模拟缴纳（status 1→2 + pay_time），条件更新带 reader_id 防越权；不联动信用分/停借。
- **信用分**：额度快照复用 `BorrowService.quota`（基础额度=档位最大可借 maxBorrow，可用额度=剩余可借 available），流水只读展示。
- **统计报表**：借阅排行前十、逾期清单（DATEDIFF 算逾期天数）、按日借还量（UNION ALL 合并借出/归还日期）、藏量与在借量对比；表格视图 + 纯 HTML/CSS/JS 柱状图（无前端框架）。
- **操作日志分页**：在 A 的 `OperationLogDao` 上新增 `count()`/`findPage()`，`OperationLogServlet` 与 `operationLog.jsp` 改分页展示。

### 4. 对外接口约定

| 接口 | 说明 |
|---|---|
| `ReservationService.reserve(readerId, bookId)` | 预约（可借数=0 + 唯一有效预约校验） |
| `ReservationService.cancel(readerId, reservationId)` | 取消本人等待中预约 |
| `FineService.pay(readerId, fineId)` | 缴纳本人未缴罚金 |

预约还书联动由 `BorrowService.returnBook()` 完成（D 不重复实现）；`ReservationDao` 与 C 的 `ReservationQueueDao` 职责分离。

### 5. 已知事项

- 信用分扣减（逾期还书扣分）归属 B 的还书流程，当前未实现；D 的信用分流水仅只读展示 credit_log 既有记录。
- 罚金缴纳为模拟，不接真实支付，缴纳后不自动恢复停借/回补信用分。

