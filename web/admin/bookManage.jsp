<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.4">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.4"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.4"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>图书管理</h1>
        <p class="sub">新增、编辑与维护图书信息，管理上下架与藏量</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-err" role="alert">${msg}</div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>${book == null ? '新增图书' : '编辑图书'}</h2></div>
        <form action="${ctx}/admin/bookManage" method="post" enctype="multipart/form-data" class="form-grid">
            <input type="hidden" name="action" value="${book == null ? 'add' : 'update'}">
            <c:if test="${book != null}">
                <input type="hidden" name="bookId" value="${book.bookId}">
            </c:if>
            <div class="field">
                <label for="isbn">ISBN <span class="req">*</span></label>
                <input class="input" type="text" id="isbn" name="isbn" value="${book.isbn}" required>
            </div>
            <div class="field">
                <label for="title">书名 <span class="req">*</span></label>
                <input class="input" type="text" id="title" name="title" value="${book.title}" required>
            </div>
            <div class="field">
                <label for="author">作者</label>
                <input class="input" type="text" id="author" name="author" value="${book.author}">
            </div>
            <div class="field">
                <label for="publisher">出版社</label>
                <input class="input" type="text" id="publisher" name="publisher" value="${book.publisher}">
            </div>
            <div class="field">
                <label for="category">分类</label>
                <input class="input" type="text" id="category" name="category" value="${book.category}">
            </div>
            <div class="field">
                <label for="publishDate">出版日期</label>
                <input class="input" type="date" id="publishDate" name="publishDate"
                       value="<fmt:formatDate value='${book.publishDate}' pattern='yyyy-MM-dd'/>">
            </div>
            <div class="field">
                <label for="totalCopies">总藏量 <span class="req">*</span></label>
                <input class="input" type="number" id="totalCopies" name="totalCopies" min="1"
                       value="${book == null ? 1 : book.totalCopies}" required>
            </div>
            <div class="field">
                <label for="cover">封面（jpg/png）</label>
                <input class="input" type="file" id="cover" name="cover" accept=".jpg,.png">
                <c:if test="${book != null}">
                    <p class="hint">当前封面：<span class="book-cover cover-g${book.bookId % 6}"><span class="cover-title">${book.title}</span></span>（不选择文件则保留原封面）</p>
                </c:if>
            </div>
            <div class="actions">
                <button class="btn btn-primary" type="submit">${book == null ? '新增' : '保存修改'}</button>
            </div>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>图书列表</h2></div>
        <form class="form-inline" action="${ctx}/admin/bookManage" method="get">
            <label for="keyword">关键词（ISBN/书名/作者）</label>
            <input class="input" type="text" id="keyword" name="keyword" value="${keyword}">
            <button class="btn btn-primary" type="submit">搜索</button>
            <a class="btn btn-plain" href="${ctx}/admin/bookManage">显示全部</a>
        </form>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>封面</th><th>ISBN</th><th>书名</th><th>作者</th><th>出版社</th>
                    <th>分类</th><th>出版日期</th><th>总藏量</th><th>在借</th><th>可借</th><th>状态</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${bookList}" var="b">
                <tr>
                    <td>${b.bookId}</td>
                    <td>
                        <div class="book-cover cover-g${b.bookId % 6}">
                            <span class="cover-title">${b.title}</span>
                        </div>
                    </td>
                    <td>${b.isbn}</td>
                    <td>${b.title}</td>
                    <td>${b.author}</td>
                    <td>${b.publisher}</td>
                    <td>${b.category}</td>
                    <td><fmt:formatDate value="${b.publishDate}" pattern="yyyy-MM-dd"/></td>
                    <td class="num">${b.totalCopies}</td>
                    <td class="num">${b.borrowedCount}</td>
                    <td class="num">${b.availableCount}</td>
                    <td>
                        <c:choose>
                            <c:when test="${b.status == 1}"><span class="tag tag-ok">上架</span></c:when>
                            <c:otherwise><span class="tag tag-muted">下架</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <a class="btn btn-plain btn-sm" href="${ctx}/admin/bookManage?bookId=${b.bookId}">编辑</a>
                        <form method="post" action="${ctx}/admin/bookManage">
                            <input type="hidden" name="action" value="${b.status == 1 ? 'offShelf' : 'onShelf'}">
                            <input type="hidden" name="bookId" value="${b.bookId}">
                            <button class="btn btn-plain btn-sm" type="submit">${b.status == 1 ? '下架' : '上架'}</button>
                        </form>
                        <form method="post" action="${ctx}/admin/bookManage" data-confirm="确认删除该图书？">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="bookId" value="${b.bookId}">
                            <button class="btn btn-danger btn-sm" type="submit">删除</button>
                        </form>
                        <form method="post" action="${ctx}/admin/bookManage">
                            <input type="hidden" name="action" value="increaseStock">
                            <input type="hidden" name="bookId" value="${b.bookId}">
                            <label for="quantity-${b.bookId}">增加藏量</label>
                            <input class="input" type="number" id="quantity-${b.bookId}" name="quantity" min="1" value="1">
                            <button class="btn btn-plain btn-sm" type="submit">增加</button>
                        </form>
                        <form method="post" action="${ctx}/admin/bookManage" data-confirm="确认登记遗失？将核减 1 本总藏量与可借数量。">
                            <input type="hidden" name="action" value="reportLoss">
                            <input type="hidden" name="bookId" value="${b.bookId}">
                            <button class="btn btn-plain btn-sm" type="submit">遗失</button>
                        </form>
                        <form method="post" action="${ctx}/admin/bookManage" data-confirm="确认登记损坏？将核减 1 本总藏量与可借数量。">
                            <input type="hidden" name="action" value="reportDamage">
                            <input type="hidden" name="bookId" value="${b.bookId}">
                            <button class="btn btn-plain btn-sm" type="submit">损坏</button>
                        </form>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty bookList}">
                    <tr><td colspan="13" class="empty">暂无图书数据</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
