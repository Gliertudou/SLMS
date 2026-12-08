<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者登录 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.3">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.3"></script>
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
        <h1>读者登录</h1>
        <p class="sub">广州理工学院图书馆借阅管理系统</p>

        <c:if test="${not empty msg or not empty param.msg}">
            <div class="alert alert-err" role="alert">${not empty msg ? msg : param.msg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="field">
                <label for="account">账号</label>
                <input class="input" type="text" id="account" name="account"
                       placeholder="手机号 / 借阅卡号" value="${param.account}" required>
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input class="input" type="password" id="password" name="password" required>
            </div>
            <div class="field">
                <label for="code">验证码</label>
                <div class="captcha-row">
                    <input class="input" type="text" id="code" name="code" maxlength="4"
                           placeholder="输入验证码" autocomplete="off" required>
                    <img class="captcha-img" id="captchaImg"
                         src="${pageContext.request.contextPath}/captcha"
                         alt="验证码" title="点击刷新验证码"
                         onclick="this.src='${pageContext.request.contextPath}/captcha?t='+Date.now()">
                </div>
            </div>
            <button class="btn btn-primary btn-block" type="submit">登录</button>
        </form>

        <p class="auth-foot">还没有账号？<a href="${pageContext.request.contextPath}/register">立即注册</a></p>
    </div>
</div>
</body>
</html>
