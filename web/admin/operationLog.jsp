<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>操作日志 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>操作日志</h2>
<table border="1" cellpadding="5">
    <tr>
        <th>ID</th><th>管理员</th><th>操作</th><th>详情</th><th>IP</th><th>时间</th>
    </tr>
    <c:forEach items="${logs}" var="log">
    <tr>
        <td>${log.opId}</td>
        <td>${log.adminName}</td>
        <td>${log.operation}</td>
        <td>${log.detail}</td>
        <td>${log.ip}</td>
        <td><fmt:formatDate value="${log.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
    </tr>
    </c:forEach>
</table>
<p><a href="${pageContext.request.contextPath}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
