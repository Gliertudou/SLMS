<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员登录 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=14">
</head>
<body>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-logo">书</div>
        <h1>管理员登录</h1>
        <p class="sub">广州理工学院图书馆借阅管理系统 · 后台</p>

        <c:if test="${not empty msg or not empty param.msg}">
            <div class="alert alert-err">${not empty msg ? msg : param.msg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/login" method="post">
            <div class="field">
                <label for="username">用户名</label>
                <input class="input" type="text" id="username" name="username" value="${param.username}" required>
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input class="input" type="password" id="password" name="password" required>
            </div>
            <button class="btn btn-primary btn-block" type="submit">登录</button>
        </form>
    </div>
</div>
</body>
</html>
