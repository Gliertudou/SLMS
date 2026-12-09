<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%-- 概览数据兜底：直接访问本 JSP（绕过 AdminHomeServlet）时也能取到统计数据 --%>
<jsp:useBean id="statsService" class="com.gzlg.slms.service.impl.StatisticsServiceImpl" scope="page"/>
<c:if test="${empty overview}">
    <c:set var="overview" value="${statsService.overview()}"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>后台管理 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.7">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.7"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>后台概览</h1>
        <p class="sub">欢迎，${sessionScope.admin.username}（${sessionScope.admin.role == 1 ? '超级管理员' : '普通管理员'}）</p>
    </div>

    <%-- 数据概览 --%>
    <div class="card">
        <div class="card-header"><h2>数据概览</h2></div>
        <div class="counts">
            <div class="count-item">
                <span class="count-num">${overview.bookCount}</span>
                <span class="count-label">在架图书</span>
            </div>
            <div class="count-item">
                <span class="count-num">${overview.readerCount}</span>
                <span class="count-label">注册读者</span>
            </div>
            <div class="count-item">
                <span class="count-num">${overview.borrowCount}</span>
                <span class="count-label">在借册数</span>
            </div>
            <div class="count-item">
                <span class="count-num">${overview.reservationCount}</span>
                <span class="count-label">待处理预约</span>
            </div>
            <div class="count-item">
                <span class="count-num">${overview.unpaidFineCount}</span>
                <span class="count-label">未缴罚金</span>
            </div>
        </div>
    </div>

    <%-- 快捷入口（图标卡片） --%>
    <div class="card">
        <div class="card-header"><h2>快捷入口</h2></div>
        <div class="quick-grid">
            <a class="quick-card" href="${ctx}/admin/readerManage">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></span>
                <span class="quick-name">读者管理</span>
                <span class="quick-desc">读者档案与状态</span>
            </a>
            <a class="quick-card" href="${ctx}/admin/bookManage">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg></span>
                <span class="quick-name">图书管理</span>
                <span class="quick-desc">图书上下架与库存</span>
            </a>
            <a class="quick-card" href="${ctx}/admin/counter">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><polyline points="1 20 1 14 7 14"/><path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"/></svg></span>
                <span class="quick-name">借还柜台</span>
                <span class="quick-desc">代借代还操作</span>
            </a>
            <a class="quick-card" href="${ctx}/admin/reservationQueue">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
                <span class="quick-name">预约队列</span>
                <span class="quick-desc">预约通知与取书</span>
            </a>
            <a class="quick-card" href="${ctx}/admin/statistics">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg></span>
                <span class="quick-name">统计报表</span>
                <span class="quick-desc">借阅排行与逾期</span>
            </a>
            <a class="quick-card" href="${ctx}/admin/operationLog">
                <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg></span>
                <span class="quick-name">操作日志</span>
                <span class="quick-desc">后台操作留痕</span>
            </a>
            <c:if test="${sessionScope.admin.role == 1}">
                <a class="quick-card" href="${ctx}/admin/adminManage">
                    <span class="quick-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg></span>
                    <span class="quick-name">账号管理</span>
                    <span class="quick-desc">管理员账号</span>
                </a>
            </c:if>
        </div>
    </div>
</main>
</div>
</body>
</html>
