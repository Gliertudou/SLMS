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
<p>共 ${pageBean.totalCount} 条记录，每页 ${pageBean.pageSize} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页</p>
<table border="1" cellpadding="5">
    <tr>
        <th>ID</th><th>管理员</th><th>操作</th><th>详情</th><th>IP</th><th>时间</th>
    </tr>
    <c:forEach items="${pageBean.list}" var="log">
    <tr>
        <td>${log.opId}</td>
        <td>${log.adminName}</td>
        <td>${log.operation}</td>
        <td>${log.detail}</td>
        <td>${log.ip}</td>
        <td><fmt:formatDate value="${log.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
    </tr>
    </c:forEach>
    <c:if test="${empty pageBean.list}">
        <tr><td colspan="6">暂无日志</td></tr>
    </c:if>
</table>

<c:if test="${pageBean.totalCount > 0}">
<p>
    <c:if test="${pageBean.hasPrev}">
        <a href="${pageContext.request.contextPath}/admin/operationLog?page=1">首页</a>
        <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.prevPage}">上一页</a>
    </c:if>
    <c:forEach var="p" begin="${pageBean.startPage}" end="${pageBean.endPage}">
        <c:choose>
            <c:when test="${p == pageBean.pageNo}"><span>${p}</span></c:when>
            <c:otherwise><a href="${pageContext.request.contextPath}/admin/operationLog?page=${p}">${p}</a></c:otherwise>
        </c:choose>
    </c:forEach>
    <c:if test="${pageBean.hasNext}">
        <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.nextPage}">下一页</a>
        <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.totalPages}">末页</a>
    </c:if>
</p>
</c:if>
<p><a href="${pageContext.request.contextPath}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
