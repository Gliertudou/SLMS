<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者中心 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=2">
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
<div class="container">
    <div class="page-head">
        <h1>读者中心</h1>
        <p class="sub">欢迎回来，${sessionScope.reader.name}</p>
    </div>

    <div class="card">
        <div class="card-header"><h2>我的信息</h2></div>
        <table class="list">
            <tr>
                <th class="col-label">借阅卡号</th>
                <td>${sessionScope.reader.cardNo}</td>
            </tr>
            <tr>
                <th>手机号</th>
                <td>${sessionScope.reader.phone}</td>
            </tr>
            <tr>
                <th>姓名</th>
                <td>${sessionScope.reader.name}</td>
            </tr>
            <tr>
                <th>信用分</th>
                <td>
                    <c:choose>
                        <c:when test="${sessionScope.reader.creditScore >= 90}">
                            <span class="tag tag-ok">${sessionScope.reader.creditScore} 分 · 良好</span>
                        </c:when>
                        <c:when test="${sessionScope.reader.creditScore >= 60}">
                            <span class="tag tag-warn">${sessionScope.reader.creditScore} 分 · 一般</span>
                        </c:when>
                        <c:otherwise>
                            <span class="tag tag-danger">${sessionScope.reader.creditScore} 分 · 偏低</span>
                        </c:otherwise>
                    </c:choose>
                </td>
            </tr>
            <tr>
                <th>账号状态</th>
                <td>
                    <c:choose>
                        <c:when test="${sessionScope.reader.status == 1}"><span class="tag tag-ok">正常</span></c:when>
                        <c:when test="${sessionScope.reader.status == 0}"><span class="tag tag-warn">停借</span></c:when>
                        <c:otherwise><span class="tag tag-muted">注销</span></c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </table>
    </div>

    <div class="card">
        <div class="card-header"><h2>快捷入口</h2></div>
        <div class="actions">
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/reader/books">图书检索</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/reader/myborrows">我的借阅</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/reader/reservation">我的预约</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/reader/fine">我的罚金</a>
            <a class="btn btn-plain" href="${pageContext.request.contextPath}/reader/credit">信用分流水</a>
        </div>
    </div>
</div>
</body>
</html>
