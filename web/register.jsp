<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>读者注册 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>读者注册</h2>
<p style="color:red;">${msg}</p>
<form action="${pageContext.request.contextPath}/register" method="post">
    <table>
        <tr>
            <td>姓名：</td>
            <td><input type="text" name="name" value="${param.name}" required></td>
        </tr>
        <tr>
            <td>手机号：</td>
            <td><input type="text" name="phone" maxlength="11" value="${param.phone}" required></td>
        </tr>
        <tr>
            <td>密码：</td>
            <td><input type="password" name="password" required>（6-16位，含字母和数字）</td>
        </tr>
        <tr>
            <td>确认密码：</td>
            <td><input type="password" name="confirmPassword" required></td>
        </tr>
        <tr>
            <td>性别：</td>
            <td>
                <select name="gender">
                    <option value="男" ${param.gender eq '男' ? 'selected' : ''}>男</option>
                    <option value="女" ${param.gender eq '女' ? 'selected' : ''}>女</option>
                </select>
            </td>
        </tr>
        <tr>
            <td>邮箱：</td>
            <td><input type="email" name="email" value="${param.email}"></td>
        </tr>
        <tr>
            <td colspan="2"><button type="submit">注册</button></td>
        </tr>
    </table>
</form>
<p>已有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a></p>
</body>
</html>
