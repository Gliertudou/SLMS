<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的预约 - 广州理工学院图书馆借阅管理系统</title>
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
        <a href="${ctx}/logout">退出登录</a>
    </span>
</div>

<div class="wrap">
    <h2>我的预约</h2>

    <c:if test="${not empty msg}">
        <div class="msg ${msgOk ? 'msg-ok' : 'msg-err'}">${fn:escapeXml(msg)}</div>
    </c:if>

    <table class="list">
        <thead>
        <tr>
            <th>书名</th>
            <th>ISBN</th>
            <th>预约时间</th>
            <th>状态</th>
            <th>排队位置</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="rv" items="${myReservations}">
            <tr>
                <td><a class="book-title" href="${ctx}/reader/book?id=${rv.bookId}">${fn:escapeXml(rv.bookTitle)}</a></td>
                <td>${fn:escapeXml(rv.isbn)}</td>
                <td><fmt:formatDate value="${rv.reserveTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td>
                    <c:choose>
                        <c:when test="${rv.status == 1}"><span class="tag tag-borrowed">等待中</span></c:when>
                        <c:when test="${rv.status == 2}"><span class="tag tag-borrowed">已通知</span></c:when>
                        <c:when test="${rv.status == 3}"><span class="tag tag-done">已取消</span></c:when>
                        <c:otherwise><span class="tag tag-done">已完成</span></c:otherwise>
                    </c:choose>
                </td>
                <td>
                    <c:choose>
                        <c:when test="${rv.status == 1}">前面还有 <strong>${rv.waitingAhead}</strong> 人</c:when>
                        <c:when test="${rv.status == 2}"><span class="stock-ok">已到书，请尽快取书</span></c:when>
                        <c:otherwise>—</c:otherwise>
                    </c:choose>
                </td>
                <td class="ops">
                    <c:if test="${rv.status == 1}">
                        <form method="post" action="${ctx}/reader/reservation"
                              onsubmit="return confirm('确认取消该预约？取消后排队序号将重排。');">
                            <input type="hidden" name="action" value="cancel"/>
                            <input type="hidden" name="reservationId" value="${rv.reservationId}"/>
                            <button type="submit" class="btn-mini btn-mini-plain">取消预约</button>
                        </form>
                    </c:if>
                </td>
            </tr>
        </c:forEach>
        <c:if test="${empty myReservations}">
            <tr>
                <td colspan="6" class="empty">暂无预约记录，去<a class="book-title" href="${ctx}/reader/books">图书检索</a>看看</td>
            </tr>
        </c:if>
        </tbody>
    </table>
</div>
</body>
</html>
