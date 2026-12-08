<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>提示 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.1">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.1"></script>
</head>
<body>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-logo">书</div>
        <h1>提示</h1>
        <div class="alert alert-err" role="alert">${empty msg ? '您访问的页面不存在或发生错误' : msg}</div>
        <a class="btn btn-primary btn-block" href="${pageContext.request.contextPath}/login">返回读者登录</a>
    </div>
</div>
</body>
</html>
