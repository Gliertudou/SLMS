<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>统计报表 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>统计报表</h2>
<p>
    <a href="${ctx}/admin/statistics?type=chart">柱状图视图</a> |
    <a href="${ctx}/admin/index.jsp">返回后台首页</a>
</p>

<h3>一、借阅排行前十</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>排名</th><th>书名</th><th>ISBN</th><th>借阅次数</th>
    </tr>
    <c:forEach items="${topBorrowed}" var="r" varStatus="st">
        <tr>
            <td>${st.index + 1}</td>
            <td>${r.title}</td>
            <td>${r.isbn}</td>
            <td>${r.borrowCount}</td>
        </tr>
    </c:forEach>
    <c:if test="${empty topBorrowed}">
        <tr><td colspan="4">暂无借阅数据</td></tr>
    </c:if>
</table>

<h3>二、逾期未还清单</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>读者</th><th>书名</th><th>ISBN</th><th>应还日期</th><th>逾期天数</th>
    </tr>
    <c:forEach items="${overdueList}" var="o">
        <tr>
            <td>${o.readerName}</td>
            <td>${o.bookTitle}</td>
            <td>${o.isbn}</td>
            <td><fmt:formatDate value="${o.dueDate}" pattern="yyyy-MM-dd"/></td>
            <td>${o.overdueDays} 天</td>
        </tr>
    </c:forEach>
    <c:if test="${empty overdueList}">
        <tr><td colspan="5">暂无逾期未还记录</td></tr>
    </c:if>
</table>

<h3>三、按日借还量</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>日期</th><th>借出量</th><th>归还量</th>
    </tr>
    <c:forEach items="${dailyStat}" var="d">
        <tr>
            <td>${d.date}</td>
            <td>${d.borrowCount}</td>
            <td>${d.returnCount}</td>
        </tr>
    </c:forEach>
    <c:if test="${empty dailyStat}">
        <tr><td colspan="3">暂无借还数据</td></tr>
    </c:if>
</table>

<h3>四、图书藏量与在借量对比</h3>
<table border="1" cellpadding="5">
    <tr>
        <th>书名</th><th>ISBN</th><th>总藏量</th><th>在借量</th><th>可借量</th>
    </tr>
    <c:forEach items="${stockList}" var="b">
        <tr>
            <td>${b.title}</td>
            <td>${b.isbn}</td>
            <td>${b.totalCopies}</td>
            <td>${b.borrowedCount}</td>
            <td>${b.availableCount}</td>
        </tr>
    </c:forEach>
    <c:if test="${empty stockList}">
        <tr><td colspan="5">暂无图书数据</td></tr>
    </c:if>
</table>

<p><a href="${ctx}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
