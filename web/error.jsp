<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>提示 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>提示</h2>
<p style="color:red;">${empty msg ? '您访问的页面不存在或发生错误' : msg}</p>
<p><a href="${pageContext.request.contextPath}/login">返回读者登录</a></p>
</body>
</html>
