<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%-- 直接访问本页（无检索参数）时回到 Servlet 统一处理，避免${pageBean}为空 --%>
<c:if test="${empty pageBean}">
    <c:redirect url="/reader/books"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>图书检索 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/reader.css"/>
</head>
<body>
<div class="topbar">
    <span class="brand">广州理工学院图书馆借阅管理系统</span>
    <span>
        <a href="${ctx}/reader/index.jsp">读者中心</a>
        <a href="${ctx}/reader/books">图书检索</a>
        <a href="${ctx}/reader/myborrows">我的借阅</a>
        <a href="${ctx}/logout">退出登录</a>
    </span>
</div>

<div class="wrap">
    <h2>图书检索</h2>

    <%-- 检索表单：GET 提交，取消勾选“仅看可借”时不会提交该参数 --%>
    <form class="search-form" method="get" action="${ctx}/reader/books">
        <label for="title">书名</label>
        <input type="text" id="title" name="title" value="${fn:escapeXml(title)}" placeholder="支持模糊查询"/>

        <label for="author">作者</label>
        <input type="text" id="author" name="author" value="${fn:escapeXml(author)}" placeholder="支持模糊查询"/>

        <label for="category">分类</label>
        <select id="category" name="category">
            <option value="">全部分类</option>
            <c:forEach var="cat" items="${categories}">
                <option value="${fn:escapeXml(cat)}" <c:if test="${cat == category}">selected</c:if>>${fn:escapeXml(cat)}</option>
            </c:forEach>
        </select>

        <label>
            <input type="checkbox" name="onlyAvailable" value="1"
                   <c:if test="${onlyAvailable}">checked</c:if>/>
            仅看可借
        </label>

        <button type="submit">检索</button>
        <a class="btn btn-plain" href="${ctx}/reader/books">重置</a>
    </form>

    <p class="result-tip">
        共检索到 ${pageBean.totalCount} 条记录，每页 ${pageBean.pageSize} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页
    </p>

    <table class="list">
        <thead>
        <tr>
            <th class="cover-cell">封面</th>
            <th>书名</th>
            <th>作者</th>
            <th>分类</th>
            <th>出版社</th>
            <th>可借 / 总藏</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="book" items="${pageBean.list}">
            <tr>
                <td class="cover-cell">
                    <c:choose>
                        <c:when test="${not empty book.cover}">
                            <img class="book-cover" src="${ctx}${book.cover}"
                                 alt="${fn:escapeXml(book.title)}封面"
                                 onerror="this.style.visibility='hidden'"/>
                        </c:when>
                        <c:otherwise>
                            <span class="cover-none">无封面</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <td>
                    <a class="book-title" href="${ctx}/reader/book?id=${book.bookId}">${fn:escapeXml(book.title)}</a>
                </td>
                <td>${fn:escapeXml(book.author)}</td>
                <td>${fn:escapeXml(book.category)}</td>
                <td>${fn:escapeXml(book.publisher)}</td>
                <td>
                    <c:choose>
                        <c:when test="${book.availableCount > 0}">
                            <span class="stock-ok">${book.availableCount}</span>
                        </c:when>
                        <c:otherwise>
                            <span class="stock-none">${book.availableCount}</span>
                        </c:otherwise>
                    </c:choose>
                    / ${book.totalCopies}
                </td>
            </tr>
        </c:forEach>
        <c:if test="${empty pageBean.list}">
            <tr>
                <td colspan="6" class="empty">没有符合条件的图书，请调整检索条件后重试</td>
            </tr>
        </c:if>
        </tbody>
    </table>

    <%-- 分页：c:url 自动对中文条件做 URL 编码，翻页不丢检索条件 --%>
    <c:url var="baseUrl" value="/reader/books">
        <c:param name="title" value="${title}"/>
        <c:param name="author" value="${author}"/>
        <c:param name="category" value="${category}"/>
        <c:param name="onlyAvailable" value="${onlyAvailable ? '1' : '0'}"/>
    </c:url>

    <c:if test="${pageBean.totalCount > 0}">
        <div class="pager">
            <span class="total">共 ${pageBean.totalPages} 页</span>

            <c:choose>
                <c:when test="${pageBean.hasPrev}">
                    <a href="${baseUrl}&amp;page=1">首页</a>
                    <a href="${baseUrl}&amp;page=${pageBean.prevPage}">上一页</a>
                </c:when>
                <c:otherwise>
                    <span class="disabled">首页</span>
                    <span class="disabled">上一页</span>
                </c:otherwise>
            </c:choose>

            <c:forEach var="p" begin="${pageBean.startPage}" end="${pageBean.endPage}">
                <c:choose>
                    <c:when test="${p == pageBean.pageNo}">
                        <span class="current">${p}</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${baseUrl}&amp;page=${p}">${p}</a>
                    </c:otherwise>
                </c:choose>
            </c:forEach>

            <c:choose>
                <c:when test="${pageBean.hasNext}">
                    <a href="${baseUrl}&amp;page=${pageBean.nextPage}">下一页</a>
                    <a href="${baseUrl}&amp;page=${pageBean.totalPages}">末页</a>
                </c:when>
                <c:otherwise>
                    <span class="disabled">下一页</span>
                    <span class="disabled">末页</span>
                </c:otherwise>
            </c:choose>
        </div>
    </c:if>
</div>
</body>
</html>
