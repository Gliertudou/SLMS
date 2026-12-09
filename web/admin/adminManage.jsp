<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>账号管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>管理员账号管理</h1>
        <p class="sub">新增管理员，管理角色、状态与密码</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-err" role="alert">${msg}</div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>新增管理员</h2></div>
        <form action="${pageContext.request.contextPath}/admin/adminManage" method="post">
            <input type="hidden" name="action" value="add">
            <div class="field">
                <label for="username">用户名 <span class="req">*</span></label>
                <input class="input" type="text" id="username" name="username" required>
            </div>
            <div class="field">
                <label for="realName">姓名</label>
                <input class="input" type="text" id="realName" name="realName">
            </div>
            <div class="field">
                <label for="password">密码 <span class="req">*</span></label>
                <input class="input" type="password" id="password" name="password" required>
                <p class="hint">6-16 位，含字母和数字</p>
            </div>
            <div class="field">
                <label for="role">角色</label>
                <select class="input" id="role" name="role">
                    <option value="1">超级管理员</option>
                    <option value="2" selected>普通管理员</option>
                </select>
            </div>
            <button class="btn btn-primary" type="submit">新增</button>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>管理员列表</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>用户名</th><th>姓名</th><th>角色</th><th>状态</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${adminList}" var="admin">
                <tr>
                    <td>${admin.adminId}</td>
                    <td>${admin.username}</td>
                    <td>${admin.realName}</td>
                    <td>
                        <c:choose>
                            <c:when test="${admin.role == 1}"><span class="tag tag-info">超级管理员</span></c:when>
                            <c:otherwise><span class="tag tag-muted">普通管理员</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${admin.status == 1}"><span class="tag tag-ok">启用</span></c:when>
                            <c:otherwise><span class="tag tag-danger">禁用</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <form method="post" action="${pageContext.request.contextPath}/admin/adminManage">
                            <input type="hidden" name="action" value="updateRole">
                            <input type="hidden" name="adminId" value="${admin.adminId}">
                            <input type="hidden" name="role" value="${admin.role == 1 ? 2 : 1}">
                            <button class="btn btn-plain btn-sm" type="submit">${admin.role == 1 ? '设为普通管理员' : '设为超级管理员'}</button>
                        </form>
                        <form method="post" action="${pageContext.request.contextPath}/admin/adminManage">
                            <input type="hidden" name="action" value="updateStatus">
                            <input type="hidden" name="adminId" value="${admin.adminId}">
                            <input type="hidden" name="status" value="${admin.status == 1 ? 0 : 1}">
                            <button class="btn btn-plain btn-sm" type="submit">${admin.status == 1 ? '禁用' : '启用'}</button>
                        </form>
                        <form method="post" action="${pageContext.request.contextPath}/admin/adminManage">
                            <input type="hidden" name="action" value="resetPassword">
                            <input type="hidden" name="adminId" value="${admin.adminId}">
                            <label for="newPassword-${admin.adminId}">新密码</label>
                            <input class="input" type="password" id="newPassword-${admin.adminId}" name="newPassword" placeholder="新密码" required>
                            <button class="btn btn-plain btn-sm" type="submit">重置密码</button>
                        </form>
                        <form method="post" action="${pageContext.request.contextPath}/admin/adminManage" data-confirm="确认删除该管理员？">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="adminId" value="${admin.adminId}">
                            <button class="btn btn-danger btn-sm" type="submit">删除</button>
                        </form>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty adminList}">
                    <tr><td colspan="6" class="empty">暂无管理员</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
