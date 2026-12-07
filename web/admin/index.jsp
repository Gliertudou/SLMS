<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>后台管理 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=2">
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>后台概览</h1>
        <p class="sub">欢迎，${sessionScope.admin.username}（${sessionScope.admin.role == 1 ? '超级管理员' : '普通管理员'}）</p>
    </div>

    <div class="card">
        <div class="card-header"><h2>快捷入口</h2></div>
        <div class="actions">
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin/readerManage">读者管理</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/bookManage">图书管理</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/counter">借还柜台</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/reservationQueue">预约队列</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/statistics">统计报表</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/operationLog">操作日志</a>
            <c:if test="${sessionScope.admin.role == 1}">
                <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/adminManage">账号管理</a>
            </c:if>
        </div>
    </div>
</main>
</div>
</body>
</html>
