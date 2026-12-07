# 组员D模块 Git 提交清单与 PR 说明

## 1. 提交清单

- **Commit**：`878d7a4f2d05a680d2cac2882d665f40fc24d87e`
- **分支**：`master`
- **提交信息**：`feat(d): 读者预约/罚金/信用分/统计报表与操作日志分页`
- **变更规模**：37 文件，+1875 行 / -7 行

### 新增文件（28 个）

```
src/com/gzlg/slms/common/BorrowRank.java
src/com/gzlg/slms/common/DailyStat.java
src/com/gzlg/slms/common/OverdueItem.java
src/com/gzlg/slms/controller/admin/StatisticsServlet.java
src/com/gzlg/slms/controller/reader/CreditServlet.java
src/com/gzlg/slms/controller/reader/FineServlet.java
src/com/gzlg/slms/controller/reader/ReservationServlet.java
src/com/gzlg/slms/dao/CreditLogDao.java
src/com/gzlg/slms/dao/FineDao.java
src/com/gzlg/slms/dao/ReservationDao.java
src/com/gzlg/slms/dao/StatisticsDao.java
src/com/gzlg/slms/dao/impl/CreditLogDaoImpl.java
src/com/gzlg/slms/dao/impl/FineDaoImpl.java
src/com/gzlg/slms/dao/impl/ReservationDaoImpl.java
src/com/gzlg/slms/dao/impl/StatisticsDaoImpl.java
src/com/gzlg/slms/service/CreditService.java
src/com/gzlg/slms/service/FineService.java
src/com/gzlg/slms/service/ReservationService.java
src/com/gzlg/slms/service/StatisticsService.java
src/com/gzlg/slms/service/impl/CreditServiceImpl.java
src/com/gzlg/slms/service/impl/FineServiceImpl.java
src/com/gzlg/slms/service/impl/ReservationServiceImpl.java
src/com/gzlg/slms/service/impl/StatisticsServiceImpl.java
web/admin/statistics.jsp
web/admin/statisticsChart.jsp
web/reader/myCredit.jsp
web/reader/myFines.jsp
web/reader/myReservations.jsp
```

### 修改文件（9 个）

```
README.md                                            （补充「十、组员D模块实现说明」）
src/com/gzlg/slms/dao/OperationLogDao.java           （新增 count()/findPage()）
src/com/gzlg/slms/dao/impl/OperationLogDaoImpl.java  （实现 count()/findPage()）
src/com/gzlg/slms/controller/admin/OperationLogServlet.java（改用 PageBean 分页）
src/com/gzlg/slms/entity/Reservation.java            （新增非表字段 waitingAhead）
web/admin/index.jsp                                  （加统计报表入口）
web/admin/operationLog.jsp                           （加分页控件）
web/reader/bookDetail.jsp                            （加预约按钮）
web/reader/index.jsp                                 （加导航入口）
```

> 注：修改 `Reservation.java`（A 的实体 Bean）、`bookDetail.jsp`（B 页面）及 OperationLog 相关（A 的日志模块）前，已在群内说明。

## 2. PR 说明

### PR 标题

```
feat(d): 读者预约/罚金/信用分/统计报表与操作日志分页
```

### PR 描述

**变更内容**

- 读者预约：可借数量=0 时预约、唯一有效预约校验、「前面还有 N 人」排队位置；取消预约与队列自动重排。
- 罚金缴纳：本人罚金展示与模拟缴纳（status 1→2）。
- 信用分流水：基础额度 / 可用额度 / 信用分 / 变更流水只读展示。
- 统计报表：借阅排行前十、逾期未还清单、按日借还量、藏量与在借量对比（表格 + 纯 HTML/CSS/JS 柱状图）。
- 操作日志：在 A 的日志模块上补充分页。

**安全与隔离**

- 所有读者端查询/写操作均带 `reader_id`（来自 Session）做本人数据隔离。
- 写操作统一 POST + 重定向（PRG），SQL 全部 PreparedStatement 防注入。
- 统计/操作日志在 `AdminFilter` 保护下。

**测试情况**

- 见 `docs/D_module_test_report.md`，34 项用例全部通过。

**接口约定**

- 预约还书联动由 `BorrowService.returnBook()` 完成（D 不重复实现）。
- `ReservationDao` 与组员C 的 `ReservationQueueDao` 职责分离。

**已知事项**

- 信用分扣减（逾期还书扣分）归属组员B还书流程，当前未实现。
- 罚金缴纳为模拟，不接真实支付。
