<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  后台顶部栏 + 侧边栏导航（静态 include 复用片段）
  本片段输出到 <main class="main"> 为止，页面负责在末尾关闭 </main> 与 </div>（.layout）。
--%>
<c:set var="path" value="${pageContext.request.servletPath}"/>
<div class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/admin/index.jsp">
        <span class="logo">书</span>
        <span>图书馆借阅管理系统 · 后台</span>
    </a>
    <div class="user">
        <span class="name">${sessionScope.admin.username}（${sessionScope.admin.role == 1 ? '超级管理员' : '普通管理员'}）</span>
        <a class="btn btn-plain btn-sm" href="${pageContext.request.contextPath}/admin/logout">退出登录</a>
    </div>
</div>
<div class="layout">
    <aside class="sidebar">
        <div class="group-title">管理</div>
        <a href="${pageContext.request.contextPath}/admin/index.jsp" class="${path eq '/admin/index.jsp' ? 'active' : ''}">概览</a>
        <a href="${pageContext.request.contextPath}/admin/readerManage" class="${path eq '/admin/readerManage' ? 'active' : ''}">读者管理</a>
        <a href="${pageContext.request.contextPath}/admin/bookManage" class="${path eq '/admin/bookManage' ? 'active' : ''}">图书管理</a>
        <a href="${pageContext.request.contextPath}/admin/counter" class="${path eq '/admin/counter' ? 'active' : ''}">借还柜台</a>
        <a href="${pageContext.request.contextPath}/admin/reservationQueue" class="${path eq '/admin/reservationQueue' ? 'active' : ''}">预约队列</a>
        <a href="${pageContext.request.contextPath}/admin/fineManage" class="${path eq '/admin/fineManage' ? 'active' : ''}">罚金管理</a>
        <div class="group-title">统计与日志</div>
        <a href="${pageContext.request.contextPath}/admin/statistics" class="${path eq '/admin/statistics' ? 'active' : ''}">统计报表</a>
        <a href="${pageContext.request.contextPath}/admin/operationLog" class="${path eq '/admin/operationLog' ? 'active' : ''}">操作日志</a>
        <c:if test="${sessionScope.admin.role == 1}">
            <div class="group-title">系统</div>
            <a href="${pageContext.request.contextPath}/admin/adminManage" class="${path eq '/admin/adminManage' ? 'active' : ''}">账号管理</a>
        </c:if>
    </aside>
    <main class="main">
