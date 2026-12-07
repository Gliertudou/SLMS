<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>后台管理 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>后台管理</h2>
<p>欢迎，${sessionScope.admin.username}（${sessionScope.admin.role == 1 ? '超级管理员' : '普通管理员'}）</p>
<ul>
    <li><a href="${pageContext.request.contextPath}/admin/readerManage">读者管理</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/bookManage">图书管理</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/counter">借还柜台</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/reservationQueue">预约队列</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/statistics">统计报表</a></li>
    <li><a href="${pageContext.request.contextPath}/admin/operationLog">操作日志</a></li>
    <c:if test="${sessionScope.admin.role == 1}">
        <li><a href="${pageContext.request.contextPath}/admin/adminManage">账号管理</a></li>
    </c:if>
</ul>
<p><a href="${pageContext.request.contextPath}/admin/logout">退出登录</a></p>
</body>
</html>
