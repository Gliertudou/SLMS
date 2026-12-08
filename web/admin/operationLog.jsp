<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>操作日志 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.3">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.3"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>操作日志</h1>
        <p class="sub">共 ${pageBean.totalCount} 条记录，每页 ${pageBean.pageSize} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页</p>
    </div>

    <div class="card">
        <div class="card-header"><h2>日志列表</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>管理员</th><th>操作</th><th>详情</th><th>IP</th><th>时间</th>
                </tr>
                </thead>
                <tbody>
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
                    <tr><td colspan="6" class="empty">暂无日志</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>

        <c:if test="${pageBean.totalCount > 0}">
        <nav class="pager" aria-label="分页">
            <c:if test="${pageBean.hasPrev}">
                <a href="${pageContext.request.contextPath}/admin/operationLog?page=1">首页</a>
                <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.prevPage}">上一页</a>
            </c:if>
            <c:forEach var="p" begin="${pageBean.startPage}" end="${pageBean.endPage}">
                <c:choose>
                    <c:when test="${p == pageBean.pageNo}"><span class="current">${p}</span></c:when>
                    <c:otherwise><a href="${pageContext.request.contextPath}/admin/operationLog?page=${p}">${p}</a></c:otherwise>
                </c:choose>
            </c:forEach>
            <c:if test="${pageBean.hasNext}">
                <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.nextPage}">下一页</a>
                <a href="${pageContext.request.contextPath}/admin/operationLog?page=${pageBean.totalPages}">末页</a>
            </c:if>
        </nav>
        </c:if>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${pageContext.request.contextPath}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
