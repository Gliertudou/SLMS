<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>读者管理 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>读者管理</h2>
<p style="color:red;">${msg}</p>

<h3>组合查询</h3>
<form action="${ctx}/admin/readerManage" method="get">
    卡号：<input type="text" name="cardNo" value="${cardNo}">
    姓名：<input type="text" name="name" value="${name}">
    学院：<input type="text" name="college" value="${college}">
    <button type="submit">查询</button>
    <a href="${ctx}/admin/readerManage">显示全部</a>
</form>

<h3>读者列表</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>ID</th><th>卡号</th><th>姓名</th><th>性别</th><th>学院</th><th>手机号</th>
        <th>邮箱</th><th>信用分</th><th>状态</th><th>操作</th>
    </tr>
    <c:forEach items="${readerList}" var="r">
    <tr>
        <td>${r.readerId}</td>
        <td>${r.cardNo}</td>
        <td>${r.name}</td>
        <td>${r.gender}</td>
        <td>${r.college}</td>
        <td>${r.phone}</td>
        <td>${r.email}</td>
        <td>${r.creditScore}</td>
        <td>
            <c:choose>
                <c:when test="${r.status == 1}">正常</c:when>
                <c:when test="${r.status == 0}">停借</c:when>
                <c:otherwise>注销</c:otherwise>
            </c:choose>
        </td>
        <td>
            <c:if test="${r.status == 1}">
                <form method="post" action="${ctx}/admin/readerManage" style="display:inline;"
                      onsubmit="return confirm('确认冻结该读者？');">
                    <input type="hidden" name="action" value="freeze">
                    <input type="hidden" name="readerId" value="${r.readerId}">
                    <button type="submit">冻结</button>
                </form>
            </c:if>
            <c:if test="${r.status == 0}">
                <form method="post" action="${ctx}/admin/readerManage" style="display:inline;"
                      onsubmit="return confirm('确认解冻该读者？');">
                    <input type="hidden" name="action" value="unfreeze">
                    <input type="hidden" name="readerId" value="${r.readerId}">
                    <button type="submit">解冻</button>
                </form>
            </c:if>
            <c:if test="${r.status != 2}">
                <form method="post" action="${ctx}/admin/readerManage" style="display:inline;"
                      onsubmit="return confirm('确认注销该读者？将校验无在借、无未缴罚金。');">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="readerId" value="${r.readerId}">
                    <button type="submit">注销</button>
                </form>
            </c:if>
        </td>
    </tr>
    </c:forEach>
</table>
<p><a href="${ctx}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
