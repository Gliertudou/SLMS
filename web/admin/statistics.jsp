<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>统计报表 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.8">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.8"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>统计报表</h1>
        <p class="sub">借阅排行、逾期清单与借还量统计</p>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/statistics?type=chart">柱状图 / 折线图视图</a>
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>

    <div class="card">
        <div class="card-header"><h2>一、借阅排行前十</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>排名</th><th>书名</th><th>ISBN</th><th>借阅次数</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${topBorrowed}" var="r" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td>${r.title}</td>
                    <td>${r.isbn}</td>
                    <td class="num">${r.borrowCount}</td>
                </tr>
                </c:forEach>
                <c:if test="${empty topBorrowed}">
                    <tr><td colspan="4" class="empty">暂无借阅数据</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><h2>二、逾期未还清单</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>读者</th><th>书名</th><th>ISBN</th><th>应还日期</th><th>逾期天数</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${overdueList}" var="o">
                <tr>
                    <td>${o.readerName}</td>
                    <td>${o.bookTitle}</td>
                    <td>${o.isbn}</td>
                    <td><fmt:formatDate value="${o.dueDate}" pattern="yyyy-MM-dd"/></td>
                    <td class="num">${o.overdueDays} 天</td>
                </tr>
                </c:forEach>
                <c:if test="${empty overdueList}">
                    <tr><td colspan="5" class="empty">暂无逾期未还记录</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><h2>三、按日借还量</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>日期</th><th>借出量</th><th>归还量</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${dailyStat}" var="d">
                <tr>
                    <td>${d.date}</td>
                    <td class="num">${d.borrowCount}</td>
                    <td class="num">${d.returnCount}</td>
                </tr>
                </c:forEach>
                <c:if test="${empty dailyStat}">
                    <tr><td colspan="3" class="empty">暂无借还数据</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><h2>四、图书藏量与在借量对比</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>书名</th><th>ISBN</th><th>总藏量</th><th>在借量</th><th>可借量</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${stockList}" var="b">
                <tr>
                    <td>${b.title}</td>
                    <td>${b.isbn}</td>
                    <td class="num">${b.totalCopies}</td>
                    <td class="num">${b.borrowedCount}</td>
                    <td class="num">${b.availableCount}</td>
                </tr>
                </c:forEach>
                <c:if test="${empty stockList}">
                    <tr><td colspan="5" class="empty">暂无图书数据</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
</div>
</body>
</html>
