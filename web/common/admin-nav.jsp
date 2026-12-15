<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  后台顶部栏 + 侧边栏导航（静态 include 复用片段）
  本片段输出到 <main class="main"> 为止，页面负责在末尾关闭 </main> 与 </div>（.layout）。
  侧边栏默认收起为图标，悬停展开显示文字（见 app.css .sidebar）。
--%>
<c:set var="path" value="${pageContext.request.servletPath}"/>
<div class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/home">
        <span class="logo">书</span>
        <span>图书馆借阅管理系统 · 后台</span>
    </a>
    <div class="user">
        <span class="name">${sessionScope.admin.username}（${sessionScope.admin.role == 1 ? '超级管理员' : '普通管理员'}）</span>
        <button class="btn btn-plain btn-sm theme-toggle" type="button" data-theme-toggle aria-pressed="false" title="切换到亮色模式">
            <svg class="ico-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
            <svg class="ico-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></svg>
        </button>
        <a class="btn btn-plain btn-sm" href="${pageContext.request.contextPath}/admin/logout">退出登录</a>
    </div>
</div>
<div class="layout">
    <aside class="sidebar">
        <div class="group-title">管理</div>
        <a href="${pageContext.request.contextPath}/admin/home" class="${path eq '/admin/home' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
            <span class="nav-label">概览</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/readerManage" class="${path eq '/admin/readerManage' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
            <span class="nav-label">读者管理</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/bookManage" class="${path eq '/admin/bookManage' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
            <span class="nav-label">图书管理</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/counter" class="${path eq '/admin/counter' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><polyline points="1 20 1 14 7 14"/><path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"/></svg>
            <span class="nav-label">借还柜台</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/reservationQueue" class="${path eq '/admin/reservationQueue' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            <span class="nav-label">预约队列</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/fineManage" class="${path eq '/admin/fineManage' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>
            <span class="nav-label">罚金管理</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/appealManage" class="${path eq '/admin/appealManage' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20h9"/><path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/></svg>
            <span class="nav-label">申诉管理</span>
        </a>
        <div class="group-title">统计与日志</div>
        <a href="${pageContext.request.contextPath}/admin/statistics" class="${path eq '/admin/statistics' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
            <span class="nav-label">统计报表</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/operationLog" class="${path eq '/admin/operationLog' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
            <span class="nav-label">操作日志</span>
        </a>
        <a href="${pageContext.request.contextPath}/admin/changeLog" class="${path eq '/admin/changeLog' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20h9"/><path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/><path d="M3 21h18"/></svg>
            <span class="nav-label">修改日志</span>
        </a>
        <c:if test="${sessionScope.admin.role == 1}">
            <div class="group-title">系统</div>
            <a href="${pageContext.request.contextPath}/admin/adminManage" class="${path eq '/admin/adminManage' ? 'active' : ''}">
                <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                <span class="nav-label">账号管理</span>
            </a>
        </c:if>
    </aside>
    <main class="main">
