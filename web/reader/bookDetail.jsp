<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:if test="${empty book}">
    <c:redirect url="/reader/books"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书详情 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=2">
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
<div class="container">
    <div class="page-head">
        <h1>图书详情</h1>
        <p class="sub">查看图书信息、藏量与借阅额度</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}">${fn:escapeXml(msg)}</div>
    </c:if>

    <div class="card">
        <div class="detail">
            <div class="detail-cover">
                <c:choose>
                    <c:when test="${not empty book.cover}">
                        <img src="${ctx}${book.cover}" alt="${fn:escapeXml(book.title)}封面"
                             onerror="this.style.visibility='hidden'"/>
                    </c:when>
                    <c:otherwise>
                        <span class="cover-none cover-none-lg">暂无封面</span>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="detail-info">
                <h2>
                    ${fn:escapeXml(book.title)}
                    <c:if test="${book.status != 1}"><span class="tag tag-danger">已下架</span></c:if>
                </h2>
                <table class="info-table">
                    <tr>
                        <th>作者</th>
                        <td>${fn:escapeXml(book.author)}</td>
                        <th>分类</th>
                        <td>${fn:escapeXml(book.category)}</td>
                    </tr>
                    <tr>
                        <th>出版社</th>
                        <td>${fn:escapeXml(book.publisher)}</td>
                        <th>出版日期</th>
                        <td><fmt:formatDate value="${book.publishDate}" pattern="yyyy-MM-dd"/></td>
                    </tr>
                    <tr>
                        <th>ISBN</th>
                        <td colspan="3">${fn:escapeXml(book.isbn)}</td>
                    </tr>
                    <tr>
                        <th>录入时间</th>
                        <td colspan="3"><fmt:formatDate value="${book.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    </tr>
                </table>
            </div>
        </div>

        <%-- 藏量统计 --%>
        <div class="counts">
            <div class="count-item">
                <span class="count-num">${book.totalCopies}</span>
                <span class="count-label">总藏量</span>
            </div>
            <div class="count-item">
                <span class="count-num">${book.availableCount}</span>
                <span class="count-label">可借数量</span>
            </div>
            <div class="count-item">
                <span class="count-num">${book.borrowedCount}</span>
                <span class="count-label">在借数量</span>
            </div>
        </div>
    </div>

    <%-- 当前读者额度 --%>
    <c:if test="${not empty quota}">
        <div class="alert alert-info">
            我的借阅额度：信用分 <strong>${quota.creditScore}</strong>（${quota.levelName}档，最多可借 ${quota.maxBorrow} 本），
            当前在借 <strong>${quota.inUse}</strong> 本，剩余可借 <strong>${quota.available}</strong> 本
        </div>
    </c:if>

    <div class="card">
        <div class="actions">
            <c:choose>
                <c:when test="${book.availableCount == 0}">
                    <form method="post" action="${ctx}/reader/reservation"
                          onsubmit="return confirm('该书当前可借数量为 0，确认预约排队？');">
                        <input type="hidden" name="action" value="reserve"/>
                        <input type="hidden" name="bookId" value="${book.bookId}"/>
                        <button type="submit" class="btn btn-primary">预约该书</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <form method="post" action="${ctx}/reader/borrow" onsubmit="return confirm('确认借阅该图书？');">
                        <input type="hidden" name="bookId" value="${book.bookId}"/>
                        <button type="submit" class="btn btn-primary">借阅该书</button>
                    </form>
                </c:otherwise>
            </c:choose>
            <a class="btn btn-plain" href="${ctx}/reader/books">返回检索</a>
        </div>
    </div>
</div>
</body>
</html>
