<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员登录 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
</head>
<body>
<button class="btn btn-plain btn-sm theme-toggle theme-fab" type="button" data-theme-toggle aria-pressed="false" title="切换到亮色模式">
    <svg class="ico-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
    <svg class="ico-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></svg>
</button>
<a class="btn btn-plain btn-sm back-fab" href="${pageContext.request.contextPath}/" title="返回平台首页">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/></svg>
    返回首页
</a>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-logo">书</div>
        <h1>管理员登录</h1>
        <p class="sub">广州理工学院图书馆借阅管理系统 · 后台</p>

        <c:if test="${not empty msg or not empty param.msg}">
            <div class="alert alert-err" role="alert">${not empty msg ? msg : param.msg}</div>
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
