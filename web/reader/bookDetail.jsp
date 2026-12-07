<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:if test="${empty book}">
    <c:redirect url="/reader/books"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>图书详情 - 广州理工学院图书馆借阅管理系统</title>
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
    <c:if test="${not empty msg}">
        <div class="msg ${msgOk ? 'msg-ok' : 'msg-err'}">${fn:escapeXml(msg)}</div>
    </c:if>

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
                <c:if test="${book.status != 1}"><span class="tag tag-off">已下架</span></c:if>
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
            <span class="count-num ${book.availableCount > 0 ? 'stock-ok' : 'stock-none'}">${book.availableCount}</span>
            <span class="count-label">可借数量</span>
        </div>
        <div class="count-item">
            <span class="count-num">${book.borrowedCount}</span>
            <span class="count-label">在借数量</span>
        </div>
    </div>

    <%-- 当前读者额度 --%>
    <c:if test="${not empty quota}">
        <p class="quota">
            我的借阅额度：信用分 <strong>${quota.creditScore}</strong>（${quota.levelName}档，最多可借 ${quota.maxBorrow} 本），
            当前在借 <strong>${quota.inUse}</strong> 本，剩余可借
            <strong class="${quota.available > 0 ? 'stock-ok' : 'stock-none'}">${quota.available}</strong> 本
        </p>
    </c:if>

    <div class="actions">
        <c:choose>
            <c:when test="${book.availableCount == 0}">
                <form method="post" action="${ctx}/reader/reservation"
                      onsubmit="return confirm('该书当前可借数量为 0，确认预约排队？');">
                    <input type="hidden" name="action" value="reserve"/>
                    <input type="hidden" name="bookId" value="${book.bookId}"/>
                    <button type="submit" class="btn-primary">预约该书</button>
                </form>
            </c:when>
            <c:otherwise>
                <form method="post" action="${ctx}/reader/borrow" onsubmit="return confirm('确认借阅该图书？');">
                    <input type="hidden" name="bookId" value="${book.bookId}"/>
                    <button type="submit" class="btn-primary">借阅该书</button>
                </form>
            </c:otherwise>
        </c:choose>
        <a class="btn btn-plain" href="${ctx}/reader/books">返回检索</a>
    </div>
</div>
</body>
</html>
