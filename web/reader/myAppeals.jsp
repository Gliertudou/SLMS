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
    <title>我的申诉 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>我的申诉</h1>
        <p class="sub">查看你对罚金的申诉记录与处理结果</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <div class="card">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>申诉ID</th>
                    <th>罚金金额（元）</th>
                    <th>罚金原因</th>
                    <th>申诉理由</th>
                    <th>提交时间</th>
                    <th>状态</th>
                    <th>处理意见</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="a" items="${myAppeals}">
                    <tr>
                        <td>${a.appealId}</td>
                        <td class="num">${a.fineAmount}</td>
                        <td>${fn:escapeXml(a.fineReason)}</td>
                        <td>${fn:escapeXml(a.reason)}</td>
                        <td><fmt:formatDate value="${a.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${a.status == 0}"><span class="tag tag-warn">待处理</span></c:when>
                                <c:when test="${a.status == 1}"><span class="tag tag-ok">已通过</span></c:when>
                                <c:otherwise><span class="tag tag-danger">已驳回</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty a.handleNote}">${fn:escapeXml(a.handleNote)}</c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty myAppeals}">
                    <tr>
                        <td colspan="7" class="empty">暂无申诉记录</td>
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
