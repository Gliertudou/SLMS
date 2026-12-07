<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>读者登录 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>读者登录</h2>
<p style="color:red;">${not empty msg ? msg : param.msg}</p>
<form action="${pageContext.request.contextPath}/login" method="post">
    <table>
        <tr>
            <td>账号：</td>
            <td><input type="text" name="account" placeholder="手机号 / 借阅卡号" value="${param.account}" required></td>
        </tr>
        <tr>
            <td>密码：</td>
            <td><input type="password" name="password" required></td>
        </tr>
        <tr>
            <td colspan="2"><button type="submit">登录</button></td>
        </tr>
    </table>
</form>
<p>还没有账号？<a href="${pageContext.request.contextPath}/register">立即注册</a></p>
</body>
</html>
