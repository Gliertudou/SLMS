<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>信用分流水 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/reader.css"/>
</head>
<body>
<div class="topbar">
    <span class="brand">广州理工学院图书馆借阅管理系统</span>
    <span>
        <a href="${ctx}/reader/index.jsp">读者中心</a>
        <a href="${ctx}/reader/books">图书检索</a>
        <a href="${ctx}/reader/myborrows">我的借阅</a>
        <a href="${ctx}/reader/reservation">我的预约</a>
        <a href="${ctx}/reader/fine">我的罚金</a>
        <a href="${ctx}/reader/credit">信用分流水</a>
        <a href="${ctx}/logout">退出登录</a>
    </span>
</div>

<div class="wrap">
    <h2>信用分流水</h2>

    <c:if test="${not empty quota}">
        <div class="counts">
            <div class="count-item">
                <span class="count-num">${quota.creditScore}</span>
                <span class="count-label">当前信用分（${quota.levelName}档）</span>
            </div>
            <div class="count-item">
                <span class="count-num">${quota.maxBorrow}</span>
                <span class="count-label">基础额度（最多可借）</span>
            </div>
            <div class="count-item">
                <span class="count-num ${quota.available > 0 ? 'stock-ok' : 'stock-none'}">${quota.available}</span>
                <span class="count-label">当前可用额度（剩余可借）</span>
            </div>
            <div class="count-item">
                <span class="count-num">${quota.inUse}</span>
                <span class="count-label">当前在借</span>
            </div>
        </div>
    </c:if>

    <table class="list">
        <thead>
        <tr>
            <th>时间</th>
            <th>变动值</th>
            <th>变动后信用分</th>
            <th>原因</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="log" items="${creditLogs}">
            <tr>
                <td><fmt:formatDate value="${log.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td>
                    <c:choose>
                        <c:when test="${log.changeValue > 0}"><span class="stock-ok">+${log.changeValue}</span></c:when>
                        <c:when test="${log.changeValue < 0}"><span class="stock-none">${log.changeValue}</span></c:when>
                        <c:otherwise>0</c:otherwise>
                    </c:choose>
                </td>
                <td>${log.creditAfter}</td>
                <td>${fn:escapeXml(log.reason)}</td>
            </tr>
        </c:forEach>
        <c:if test="${empty creditLogs}">
            <tr>
                <td colspan="4" class="empty">暂无信用分变动记录</td>
            </tr>
        </c:if>
        </tbody>
    </table>
</div>
</body>
</html>
