<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者注册 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.5">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.5"></script>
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
        <h1>读者注册</h1>
        <p class="sub">注册后信用分默认 100，即可借阅图书</p>

        <c:if test="${not empty msg}">
            <div class="alert alert-err" role="alert">${msg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="field">
                <label for="name">姓名<span class="req"> *</span></label>
                <input class="input" type="text" id="name" name="name" value="${param.name}" required>
            </div>
            <div class="field">
                <label for="phone">手机号<span class="req"> *</span></label>
                <input class="input" type="text" id="phone" name="phone" maxlength="11"
                       value="${param.phone}" placeholder="11 位手机号" required>
            </div>
            <div class="field">
                <label for="password">密码<span class="req"> *</span></label>
                <input class="input" type="password" id="password" name="password"
                       placeholder="6-16 位，同时含字母和数字" required>
            </div>
            <div class="field">
                <label for="confirmPassword">确认密码<span class="req"> *</span></label>
                <input class="input" type="password" id="confirmPassword" name="confirmPassword" required>
            </div>
            <div class="field">
                <label for="gender">性别</label>
                <select class="input" id="gender" name="gender">
                    <option value="男" ${param.gender eq '男' ? 'selected' : ''}>男</option>
                    <option value="女" ${param.gender eq '女' ? 'selected' : ''}>女</option>
                </select>
            </div>
            <div class="field">
                <label for="college">学院 / 专业<span class="req"> *</span></label>
                <select class="input" id="college" name="college" required>
                    <option value="">请选择学院</option>
                    <option value="计算机学院" ${param.college eq '计算机学院' ? 'selected' : ''}>计算机学院</option>
                    <option value="电子信息学院" ${param.college eq '电子信息学院' ? 'selected' : ''}>电子信息学院</option>
                    <option value="机械工程学院" ${param.college eq '机械工程学院' ? 'selected' : ''}>机械工程学院</option>
                    <option value="外国语学院" ${param.college eq '外国语学院' ? 'selected' : ''}>外国语学院</option>
                    <option value="经济管理学院" ${param.college eq '经济管理学院' ? 'selected' : ''}>经济管理学院</option>
                    <option value="艺术设计学院" ${param.college eq '艺术设计学院' ? 'selected' : ''}>艺术设计学院</option>
                </select>
            </div>
            <div class="field">
                <label for="email">邮箱</label>
                <input class="input" type="email" id="email" name="email" value="${param.email}">
            </div>
            <button class="btn btn-primary btn-block" type="submit">注册</button>
        </form>

        <p class="auth-foot">已有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a></p>
    </div>
</div>
</body>
</html>
