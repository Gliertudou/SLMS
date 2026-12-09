<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>预约队列管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.7">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.7"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.7"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>预约队列管理</h1>
        <p class="sub">查询图书预约等待队列并标记到书通知</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-err" role="alert">${msg}</div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>查询等待队列</h2></div>
        <form class="form-inline" action="${ctx}/admin/reservationQueue" method="get">
            <label for="isbn">图书ISBN</label>
            <input class="input" type="text" id="isbn" name="isbn" value="${queueIsbn}" required>
            <button class="btn btn-primary" type="submit">查询等待队列</button>
        </form>
    </div>

    <c:if test="${queue != null}">
    <div class="card">
        <div class="card-header"><h2>「${queueIsbn}」的等待队列（${queue.size()} 人）</h2></div>
        <c:if test="${empty queue}">
            <p class="empty">暂无等待预约。</p>
        </c:if>
        <c:if test="${not empty queue}">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>序号</th><th>书名</th><th>读者</th><th>预约时间</th><th>状态</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${queue}" var="rv" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td>${rv.bookTitle}</td>
                    <td>${rv.readerName}</td>
                    <td><fmt:formatDate value="${rv.reserveTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${rv.status == 1}"><span class="tag tag-info">等待中</span></c:when>
                            <c:when test="${rv.status == 2}"><span class="tag tag-warn">已通知</span></c:when>
                            <c:when test="${rv.status == 3}"><span class="tag tag-muted">已取消</span></c:when>
                            <c:otherwise><span class="tag tag-ok">已完成</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <form method="post" action="${ctx}/admin/reservationQueue" data-confirm="确认该书已到，标记到书通知？">
                            <input type="hidden" name="action" value="notify">
                            <input type="hidden" name="reservationId" value="${rv.reservationId}">
                            <input type="hidden" name="returnIsbn" value="${queueIsbn}">
                            <button class="btn btn-plain btn-sm" type="submit">标记到书通知</button>
                        </form>
                    </td>
                </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        </c:if>
    </div>
    </c:if>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
