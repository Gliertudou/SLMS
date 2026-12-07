<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>预约队列管理 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>预约队列管理</h2>
<p style="color:red;">${msg}</p>

<form action="${ctx}/admin/reservationQueue" method="get">
    图书ISBN：<input type="text" name="isbn" value="${queueIsbn}" required>
    <button type="submit">查询等待队列</button>
</form>

<c:if test="${queue != null}">
    <p>「${queueIsbn}」的等待队列（${queue.size()} 人）：</p>
    <c:if test="${empty queue}">
        <p>暂无等待预约。</p>
    </c:if>
    <c:if test="${not empty queue}">
        <table border="1" cellpadding="5">
            <tr>
                <th>序号</th><th>书名</th><th>读者</th><th>预约时间</th><th>状态</th><th>操作</th>
            </tr>
            <c:forEach items="${queue}" var="rv" varStatus="st">
            <tr>
                <td>${st.index + 1}</td>
                <td>${rv.bookTitle}</td>
                <td>${rv.readerName}</td>
                <td><fmt:formatDate value="${rv.reserveTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td>${rv.status == 1 ? '等待中' : (rv.status == 2 ? '已通知' : (rv.status == 3 ? '已取消' : '已完成'))}</td>
                <td>
                    <form method="post" action="${ctx}/admin/reservationQueue"
                          onsubmit="return confirm('确认该书已到，标记到书通知？');">
                        <input type="hidden" name="action" value="notify">
                        <input type="hidden" name="reservationId" value="${rv.reservationId}">
                        <input type="hidden" name="returnIsbn" value="${queueIsbn}">
                        <button type="submit">标记到书通知</button>
                    </form>
                </td>
            </tr>
            </c:forEach>
        </table>
    </c:if>
</c:if>

<p><a href="${ctx}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
