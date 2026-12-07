<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>账号管理 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>管理员账号管理</h2>
<p style="color:red;">${msg}</p>

<h3>新增管理员</h3>
<form action="${pageContext.request.contextPath}/admin/adminManage" method="post">
    <input type="hidden" name="action" value="add">
    用户名：<input type="text" name="username" required>
    姓名：<input type="text" name="realName">
    密码：<input type="password" name="password" required>（6-16位，含字母和数字）
    角色：
    <select name="role">
        <option value="1">超级管理员</option>
        <option value="2" selected>普通管理员</option>
    </select>
    <button type="submit">新增</button>
</form>

<h3>管理员列表</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>ID</th><th>用户名</th><th>姓名</th><th>角色</th><th>状态</th><th>操作</th>
    </tr>
    <c:forEach items="${adminList}" var="admin">
    <tr>
        <td>${admin.adminId}</td>
        <td>${admin.username}</td>
        <td>${admin.realName}</td>
        <td>${admin.role == 1 ? '超级管理员' : '普通管理员'}</td>
        <td>${admin.status == 1 ? '启用' : '禁用'}</td>
        <td>
            <form method="post" action="${pageContext.request.contextPath}/admin/adminManage" style="display:inline;">
                <input type="hidden" name="action" value="updateRole">
                <input type="hidden" name="adminId" value="${admin.adminId}">
                <input type="hidden" name="role" value="${admin.role == 1 ? 2 : 1}">
                <button type="submit">${admin.role == 1 ? '设为普通管理员' : '设为超级管理员'}</button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/admin/adminManage" style="display:inline;">
                <input type="hidden" name="action" value="updateStatus">
                <input type="hidden" name="adminId" value="${admin.adminId}">
                <input type="hidden" name="status" value="${admin.status == 1 ? 0 : 1}">
                <button type="submit">${admin.status == 1 ? '禁用' : '启用'}</button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/admin/adminManage" style="display:inline;">
                <input type="hidden" name="action" value="resetPassword">
                <input type="hidden" name="adminId" value="${admin.adminId}">
                <input type="password" name="newPassword" placeholder="新密码" required>
                <button type="submit">重置密码</button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/admin/adminManage" style="display:inline;"
                  onsubmit="return confirm('确认删除该管理员？');">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="adminId" value="${admin.adminId}">
                <button type="submit">删除</button>
            </form>
        </td>
    </tr>
    </c:forEach>
</table>
<p><a href="${pageContext.request.contextPath}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
