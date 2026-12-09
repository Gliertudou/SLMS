<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者中心 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <%-- 账号冻结提示：状态 0（停借）时始终在首页顶部展示 --%>
    <c:if test="${sessionScope.reader.status == 0}">
        <div class="frozen-banner" role="alert">
            <span class="frozen-ico">!</span>
            <div class="frozen-text">
                <strong>账号已被冻结（停借）</strong>
                <p>当前账号无法借书、续借或预约。请先归还逾期图书、缴清罚金，再联系图书馆管理员办理解冻。</p>
            </div>
        </div>
    </c:if>
    <div class="page-head">
        <h1>读者中心</h1>
        <p class="sub">欢迎回来，${sessionScope.reader.name}</p>
    </div>

    <%-- 借阅概览 --%>
    <div class="card">
        <div class="card-header"><h2>借阅概览</h2></div>
        <div class="counts">
            <div class="count-item">
                <span class="count-num">${empty quota ? '-' : quota.inUse}</span>
                <span class="count-label">当前在借</span>
            </div>
            <div class="count-item">
                <span class="count-num">${empty quota ? '-' : quota.available}</span>
                <span class="count-label">剩余可借</span>
            </div>
            <div class="count-item">
                <span class="count-num">${activeReservations}</span>
                <span class="count-label">进行中预约</span>
            </div>
            <div class="count-item">
                <span class="count-num">${unpaidFines}</span>
                <span class="count-label">未缴罚金</span>
            </div>
        </div>
    </div>

    <%-- 图书管理规则公告栏 --%>
    <div class="card notice-card">
        <div class="card-header notice-head">
            <h2>借阅规则公告</h2>
            <span class="notice-tag">NOTICE</span>
        </div>
        <ul class="notice-list">
            <li class="notice-item">
                <span class="notice-num">01</span>
                <p class="notice-text">借期 <strong>30 天</strong>，可借册数按信用分档位：<strong>≥90 借 5 本</strong>，80—89 借 4 本，60—79 借 3 本，低于 60 分暂停借阅。</p>
            </li>
            <li class="notice-item">
                <span class="notice-num">02</span>
                <p class="notice-text">未逾期且无人预约时可续借，<strong>每册限续借 1 次</strong>，续借后到期日顺延 30 天。</p>
            </li>
            <li class="notice-item">
                <span class="notice-num">03</span>
                <p class="notice-text">图书 <strong>可借复本为 0</strong> 时才可预约，到书后系统按排队顺序通知，请及时到馆取书。</p>
            </li>
            <li class="notice-item">
                <span class="notice-num">04</span>
                <p class="notice-text">逾期按自然日计费：1—7 天 <strong>0.20 元/天</strong>，8—14 天 0.50 元/天，15 天及以上 1.00 元/天。</p>
            </li>
            <li class="notice-item">
                <span class="notice-num">05</span>
                <p class="notice-text">逾期未还或存在未缴罚金会影响信用记录与借阅额度，请<strong>按期归还、及时缴纳</strong>。</p>
            </li>
            <li class="notice-item">
                <span class="notice-num">06</span>
                <p class="notice-text">借阅后可对图书进行 <strong>1—5 星评分与评论</strong>，每人每书一条，可随时修改。</p>
            </li>
        </ul>
    </div>

    <%-- 我的信息 --%>
    <div class="card">
        <div class="card-header"><h2>我的信息</h2></div>
        <table class="list">
            <tr>
                <th class="col-label">借阅卡号</th>
                <td>${sessionScope.reader.cardNo}</td>
            </tr>
            <tr>
                <th>手机号</th>
                <td>${sessionScope.reader.phone}</td>
            </tr>
            <tr>
                <th>姓名</th>
                <td>${sessionScope.reader.name}</td>
            </tr>
            <tr>
                <th>信用分</th>
                <td>
                    <c:choose>
                        <c:when test="${sessionScope.reader.creditScore >= 90}">
                            <span class="tag tag-ok">${sessionScope.reader.creditScore} 分 · 良好</span>
                        </c:when>
                        <c:when test="${sessionScope.reader.creditScore >= 60}">
                            <span class="tag tag-warn">${sessionScope.reader.creditScore} 分 · 一般</span>
                        </c:when>
                        <c:otherwise>
                            <span class="tag tag-danger">${sessionScope.reader.creditScore} 分 · 偏低</span>
                        </c:otherwise>
                    </c:choose>
                </td>
            </tr>
            <tr>
                <th>账号状态</th>
                <td>
                    <c:choose>
                        <c:when test="${sessionScope.reader.status == 1}"><span class="tag tag-ok">正常</span></c:when>
                        <c:when test="${sessionScope.reader.status == 0}"><span class="tag tag-warn">停借</span></c:when>
                        <c:otherwise><span class="tag tag-muted">注销</span></c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </table>
    </div>

    <%-- 快捷入口（图标卡片） --%>
    <div class="card">
        <div class="card-header"><h2>快捷入口</h2></div>
        <div class="quick-grid">
            <a class="quick-card" href="${ctx}/reader/books">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <span class="quick-name">图书检索</span>
                <span class="quick-desc">海量图书，快速检索</span>
            </a>
            <a class="quick-card" href="${ctx}/reader/myborrows">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
                <span class="quick-name">我的借阅</span>
                <span class="quick-desc">借阅记录与续借</span>
            </a>
            <a class="quick-card" href="${ctx}/reader/reservation">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                <span class="quick-name">我的预约</span>
                <span class="quick-desc">预约排队进度</span>
            </a>
            <a class="quick-card" href="${ctx}/reader/fine">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg></span>
                <span class="quick-name">我的罚金</span>
                <span class="quick-desc">罚金查询与缴纳</span>
            </a>
            <a class="quick-card" href="${ctx}/reader/credit">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="7"/><polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88"/></svg></span>
                <span class="quick-name">信用分流水</span>
                <span class="quick-desc">信用变动记录</span>
            </a>
        </div>
    </div>
</main>
</div>
</body>
</html>
