<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>读者中心 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>读者中心</h2>
<p>欢迎，${sessionScope.reader.name}！</p>
<table>
    <tr><td>借阅卡号：</td><td>${sessionScope.reader.cardNo}</td></tr>
    <tr><td>手机号：</td><td>${sessionScope.reader.phone}</td></tr>
    <tr><td>信用分：</td><td>${sessionScope.reader.creditScore}</td></tr>
</table>
<p>
    <a href="${pageContext.request.contextPath}/reader/books">图书检索</a> |
    <a href="${pageContext.request.contextPath}/reader/myborrows">我的借阅</a> |
    <a href="${pageContext.request.contextPath}/reader/reservation">我的预约</a> |
    <a href="${pageContext.request.contextPath}/reader/fine">我的罚金</a> |
    <a href="${pageContext.request.contextPath}/reader/credit">信用分流水</a> |
    <a href="${pageContext.request.contextPath}/logout">退出登录</a>
</p>
</body>
</html>
