<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  读者端顶部栏 + 侧边导航（静态 include 复用片段，与后台导航结构一致）
  本片段输出到 <main class="main"> 为止，页面负责在末尾关闭 </main> 与 </div>（.layout）。
  侧边栏默认收起为图标，悬停展开显示文字（见 app.css .sidebar）。
--%>
<c:set var="path" value="${pageContext.request.servletPath}"/>
<div class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/reader/home">
        <span class="logo">书</span>
        <span>图书馆借阅管理系统</span>
    </a>
    <div class="user">
        <span class="name">${sessionScope.reader.name}</span>
        <button class="btn btn-plain btn-sm theme-toggle" type="button" data-theme-toggle aria-pressed="false" title="切换到亮色模式">
            <svg class="ico-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
            <svg class="ico-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></svg>
        </button>
        <a class="btn btn-plain btn-sm" href="${pageContext.request.contextPath}/logout">退出登录</a>
    </div>
</div>
<div class="layout">
    <aside class="sidebar">
        <div class="group-title">借阅</div>
        <a href="${pageContext.request.contextPath}/reader/home" class="${path eq '/reader/home' or path eq '/reader/index.jsp' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
            <span class="nav-label">首页</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/books" class="${path eq '/reader/books' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <span class="nav-label">图书检索</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/myborrows" class="${path eq '/reader/myborrows' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
            <span class="nav-label">我的借阅</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/reservation" class="${path eq '/reader/reservation' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
            <span class="nav-label">我的预约</span>
        </a>
        <div class="group-title">账户</div>
        <a href="${pageContext.request.contextPath}/reader/profile" class="${path eq '/reader/profile' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
            <span class="nav-label">个人主页</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/fine" class="${path eq '/reader/fine' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>
            <span class="nav-label">我的罚金</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/appeal" class="${path eq '/reader/appeal' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20h9"/><path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/></svg>
            <span class="nav-label">我的申诉</span>
        </a>
        <a href="${pageContext.request.contextPath}/reader/credit" class="${path eq '/reader/credit' ? 'active' : ''}">
            <svg class="nav-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="7"/><polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88"/></svg>
            <span class="nav-label">信用分</span>
        </a>
    </aside>
    <main class="main">
