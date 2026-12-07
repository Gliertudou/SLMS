<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理员登录 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>管理员登录</h2>
<p style="color:red;">${msg}</p>
<form action="${pageContext.request.contextPath}/admin/login" method="post">
    <table>
        <tr>
            <td>用户名：</td>
            <td><input type="text" name="username" value="${param.username}" required></td>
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
</body>
</html>
