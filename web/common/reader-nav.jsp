<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 读者端顶部导航（静态 include 复用片段） --%>
<c:set var="path" value="${pageContext.request.servletPath}"/>
<div class="topbar">
    <a class="brand" href="${pageContext.request.contextPath}/reader/index.jsp">
        <span class="logo">书</span>
        <span>图书馆借阅管理系统</span>
    </a>
    <nav class="nav">
        <a href="${pageContext.request.contextPath}/reader/index.jsp" class="${path eq '/reader/index.jsp' ? 'active' : ''}">首页</a>
        <a href="${pageContext.request.contextPath}/reader/books" class="${path eq '/reader/books' ? 'active' : ''}">图书检索</a>
        <a href="${pageContext.request.contextPath}/reader/myborrows" class="${path eq '/reader/myborrows' ? 'active' : ''}">我的借阅</a>
        <a href="${pageContext.request.contextPath}/reader/reservation" class="${path eq '/reader/reservation' ? 'active' : ''}">我的预约</a>
        <a href="${pageContext.request.contextPath}/reader/fine" class="${path eq '/reader/fine' ? 'active' : ''}">我的罚金</a>
        <a href="${pageContext.request.contextPath}/reader/credit" class="${path eq '/reader/credit' ? 'active' : ''}">信用分</a>
    </nav>
    <div class="user">
        <span class="name">${sessionScope.reader.name}</span>
        <a class="btn btn-plain btn-sm" href="${pageContext.request.contextPath}/logout">退出登录</a>
    </div>
</div>
