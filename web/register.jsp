<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者注册 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=11">
</head>
<body>
<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-logo">书</div>
        <h1>读者注册</h1>
        <p class="sub">注册后信用分默认 100，即可借阅图书</p>

        <c:if test="${not empty msg}">
            <div class="alert alert-err">${msg}</div>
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
