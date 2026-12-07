<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的罚金 - 广州理工学院图书馆借阅管理系统</title>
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
    <h2>我的罚金</h2>

    <c:if test="${not empty msg}">
        <div class="msg ${msgOk ? 'msg-ok' : 'msg-err'}">${fn:escapeXml(msg)}</div>
    </c:if>

    <table class="list">
        <thead>
        <tr>
            <th>关联图书</th>
            <th>金额（元）</th>
            <th>原因</th>
            <th>产生时间</th>
            <th>缴纳时间</th>
            <th>状态</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="f" items="${myFines}">
            <tr>
                <td>${not empty f.bookTitle ? fn:escapeXml(f.bookTitle) : '—'}</td>
                <td><fmt:formatNumber value="${f.amount}" type="number"
                                      minFractionDigits="2" maxFractionDigits="2"/></td>
                <td>${fn:escapeXml(f.reason)}</td>
                <td><fmt:formatDate value="${f.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td>
                    <c:choose>
                        <c:when test="${not empty f.payTime}">
                            <fmt:formatDate value="${f.payTime}" pattern="yyyy-MM-dd HH:mm"/>
                        </c:when>
                        <c:otherwise>—</c:otherwise>
                    </c:choose>
                </td>
                <td>
                    <c:choose>
                        <c:when test="${f.status == 1}"><span class="tag tag-overdue">未缴纳</span></c:when>
                        <c:otherwise><span class="tag tag-done">已缴纳</span></c:otherwise>
                    </c:choose>
                </td>
                <td class="ops">
                    <c:if test="${f.status == 1}">
                        <form method="post" action="${ctx}/reader/fine"
                              onsubmit="return confirm('确认缴纳该笔罚金？');">
                            <input type="hidden" name="action" value="pay"/>
                            <input type="hidden" name="fineId" value="${f.fineId}"/>
                            <button type="submit" class="btn-mini">缴纳</button>
                        </form>
                    </c:if>
                </td>
            </tr>
        </c:forEach>
        <c:if test="${empty myFines}">
            <tr>
                <td colspan="7" class="empty">暂无罚金记录</td>
            </tr>
        </c:if>
        </tbody>
    </table>
</div>
</body>
</html>
