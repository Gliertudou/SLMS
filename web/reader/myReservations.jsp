<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的预约 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>我的预约</h1>
        <p class="sub">查看和管理你的预约记录</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <div class="card">
        <div class="table-wrap">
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
                        <td><a href="${ctx}/reader/book?id=${rv.bookId}">${fn:escapeXml(rv.bookTitle)}</a></td>
                        <td>${fn:escapeXml(rv.isbn)}</td>
                        <td><fmt:formatDate value="${rv.reserveTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${rv.status == 1}"><span class="tag tag-info">等待中</span></c:when>
                                <c:when test="${rv.status == 2}"><span class="tag tag-warn">已通知</span></c:when>
                                <c:when test="${rv.status == 3}"><span class="tag tag-muted">已取消</span></c:when>
                                <c:otherwise><span class="tag tag-ok">已完成</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${rv.status == 1}">前面还有 <strong>${rv.waitingAhead}</strong> 人</c:when>
                                <c:when test="${rv.status == 2}"><span class="tag tag-ok">已到书，请尽快取书</span></c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </td>
                        <td class="ops">
                            <c:if test="${rv.status == 1}">
                                <form method="post" action="${ctx}/reader/reservation"
                                      data-confirm="确认取消该预约？取消后排队序号将重排。">
                                    <input type="hidden" name="action" value="cancel"/>
                                    <input type="hidden" name="reservationId" value="${rv.reservationId}"/>
                                    <button type="submit" class="btn btn-plain btn-sm">取消预约</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty myReservations}">
                    <tr>
                        <td colspan="6" class="empty">暂无预约记录，去<a href="${ctx}/reader/books">图书检索</a>看看</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
</div>
</body>
</html>
