<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%-- 直接访问本页（无检索参数）时回到 Servlet 统一处理，避免${pageBean}为空 --%>
<c:if test="${empty pageBean}">
    <c:redirect url="/reader/books"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书检索 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>图书检索</h1>
        <p class="sub">共检索到 ${pageBean.totalCount} 条记录，每页 ${pageBean.pageSize} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页</p>
    </div>

    <div class="card">
        <div class="card-header"><h2>检索条件</h2></div>
        <%-- 检索表单：GET 提交，取消勾选“仅看可借”时不会提交该参数 --%>
        <form method="get" action="${ctx}/reader/books">
            <div class="field">
                <label for="title">书名</label>
                <input type="text" class="input" id="title" name="title" value="${fn:escapeXml(title)}" placeholder="支持模糊查询"/>
            </div>
            <div class="field">
                <label for="author">作者</label>
                <input type="text" class="input" id="author" name="author" value="${fn:escapeXml(author)}" placeholder="支持模糊查询"/>
            </div>
            <div class="field">
                <label for="category">分类</label>
                <select class="input" id="category" name="category">
                    <option value="">全部分类</option>
                    <c:forEach var="cat" items="${categories}">
                        <option value="${fn:escapeXml(cat)}" <c:if test="${cat == category}">selected</c:if>>${fn:escapeXml(cat)}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="field">
                <label for="onlyAvailable">
                    <input type="checkbox" id="onlyAvailable" name="onlyAvailable" value="1"
                           <c:if test="${onlyAvailable}">checked</c:if>/>
                    仅看可借
                </label>
            </div>
            <div class="actions">
                <button type="submit" class="btn btn-primary">检索</button>
                <a class="btn btn-plain" href="${ctx}/reader/books">重置</a>
            </div>
        </form>
    </div>

    <c:if test="${not empty recommendBooks}">
        <div class="card recommend-card">
            <div class="card-header">
                <h2>为你推荐</h2>
                <span class="recommend-hint">
                    <c:choose>
                        <c:when test="${not empty recommendCollege}">根据「${fn:escapeXml(recommendCollege)}」为你精选</c:when>
                        <c:otherwise>热门图书</c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="recommend-grid">
                <c:forEach var="rb" items="${recommendBooks}">
                    <a class="recommend-item" href="${ctx}/reader/book?id=${rb.bookId}">
                        <div class="book-cover cover-g${rb.bookId % 6}">
                            <span class="cover-title">${fn:escapeXml(rb.title)}</span>
                        </div>
                        <div class="recommend-meta">
                            <span class="recommend-title">${fn:escapeXml(rb.title)}</span>
                            <span class="recommend-cat">${fn:escapeXml(rb.category)}</span>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>检索结果</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>封面</th>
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
                        <td>
                            <div class="book-cover cover-g${book.bookId % 6}">
                                <span class="cover-title">${fn:escapeXml(book.title)}</span>
                            </div>
                        </td>
                        <td>
                            <a href="${ctx}/reader/book?id=${book.bookId}">${fn:escapeXml(book.title)}</a>
                        </td>
                        <td>${fn:escapeXml(book.author)}</td>
                        <td>${fn:escapeXml(book.category)}</td>
                        <td>${fn:escapeXml(book.publisher)}</td>
                        <td>
                            <c:choose>
                                <c:when test="${book.availableCount > 0}">
                                    <span class="tag tag-ok">${book.availableCount}</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="tag tag-danger">${book.availableCount}</span>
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
        </div>

        <%-- 分页：c:url 自动对中文条件做 URL 编码，翻页不丢检索条件 --%>
        <c:url var="baseUrl" value="/reader/books">
            <c:param name="title" value="${title}"/>
            <c:param name="author" value="${author}"/>
            <c:param name="category" value="${category}"/>
            <c:param name="onlyAvailable" value="${onlyAvailable ? '1' : '0'}"/>
        </c:url>

        <c:if test="${pageBean.totalCount > 0}">
            <div class="pager" role="navigation" aria-label="分页">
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
</main>
</div>
</body>
</html>
