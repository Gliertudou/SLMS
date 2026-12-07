<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>图书管理 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>图书管理</h2>
<p style="color:red;">${msg}</p>

<h3>${book == null ? '新增图书' : '编辑图书'}</h3>
<form action="${ctx}/admin/bookManage" method="post" enctype="multipart/form-data">
    <input type="hidden" name="action" value="${book == null ? 'add' : 'update'}">
    <c:if test="${book != null}">
        <input type="hidden" name="bookId" value="${book.bookId}">
    </c:if>
    <table>
        <tr><td>ISBN：</td><td><input type="text" name="isbn" value="${book.isbn}" required></td></tr>
        <tr><td>书名：</td><td><input type="text" name="title" value="${book.title}" required></td></tr>
        <tr><td>作者：</td><td><input type="text" name="author" value="${book.author}"></td></tr>
        <tr><td>出版社：</td><td><input type="text" name="publisher" value="${book.publisher}"></td></tr>
        <tr><td>分类：</td><td><input type="text" name="category" value="${book.category}"></td></tr>
        <tr><td>出版日期：</td><td>
            <input type="date" name="publishDate"
                   value="<fmt:formatDate value='${book.publishDate}' pattern='yyyy-MM-dd'/>">
        </td></tr>
        <tr><td>总藏量：</td><td>
            <input type="number" name="totalCopies" min="1"
                   value="${book == null ? 1 : book.totalCopies}" required>
        </td></tr>
        <tr><td>封面(jpg/png)：</td><td>
            <input type="file" name="cover" accept=".jpg,.png">
            <c:if test="${book != null && book.cover != null}">
                <br>当前封面：<img src="${ctx}${book.cover}" width="60" alt="封面">
                <span>（不选择文件则保留原封面）</span>
            </c:if>
        </td></tr>
        <tr><td colspan="2">
            <button type="submit">${book == null ? '新增' : '保存修改'}</button>
        </td></tr>
    </table>
</form>

<h3>图书列表</h3>
<form action="${ctx}/admin/bookManage" method="get">
    关键词（ISBN/书名/作者）：<input type="text" name="keyword" value="${keyword}">
    <button type="submit">搜索</button>
    <a href="${ctx}/admin/bookManage">显示全部</a>
</form>

<table border="1" cellpadding="5">
    <tr>
        <th>ID</th><th>封面</th><th>ISBN</th><th>书名</th><th>作者</th><th>出版社</th>
        <th>分类</th><th>出版日期</th><th>总藏量</th><th>在借</th><th>可借</th><th>状态</th><th>操作</th>
    </tr>
    <c:forEach items="${bookList}" var="b">
    <tr>
        <td>${b.bookId}</td>
        <td>
            <c:if test="${b.cover != null}">
                <img src="${ctx}${b.cover}" width="40" alt="封面">
            </c:if>
        </td>
        <td>${b.isbn}</td>
        <td>${b.title}</td>
        <td>${b.author}</td>
        <td>${b.publisher}</td>
        <td>${b.category}</td>
        <td><fmt:formatDate value="${b.publishDate}" pattern="yyyy-MM-dd"/></td>
        <td>${b.totalCopies}</td>
        <td>${b.borrowedCount}</td>
        <td>${b.availableCount}</td>
        <td>${b.status == 1 ? '上架' : '下架'}</td>
        <td>
            <a href="${ctx}/admin/bookManage?bookId=${b.bookId}">编辑</a>
            <form method="post" action="${ctx}/admin/bookManage" style="display:inline;">
                <input type="hidden" name="action" value="${b.status == 1 ? 'offShelf' : 'onShelf'}">
                <input type="hidden" name="bookId" value="${b.bookId}">
                <button type="submit">${b.status == 1 ? '下架' : '上架'}</button>
            </form>
            <form method="post" action="${ctx}/admin/bookManage" style="display:inline;"
                  onsubmit="return confirm('确认删除该图书？');">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="bookId" value="${b.bookId}">
                <button type="submit">删除</button>
            </form>
            <br>
            <form method="post" action="${ctx}/admin/bookManage" style="display:inline;">
                <input type="hidden" name="action" value="increaseStock">
                <input type="hidden" name="bookId" value="${b.bookId}">
                增加藏量：<input type="number" name="quantity" min="1" value="1" style="width:50px;">
                <button type="submit">增加</button>
            </form>
            <form method="post" action="${ctx}/admin/bookManage" style="display:inline;"
                  onsubmit="return confirm('确认登记遗失？将核减 1 本总藏量与可借数量。');">
                <input type="hidden" name="action" value="reportLoss">
                <input type="hidden" name="bookId" value="${b.bookId}">
                <button type="submit">遗失</button>
            </form>
            <form method="post" action="${ctx}/admin/bookManage" style="display:inline;"
                  onsubmit="return confirm('确认登记损坏？将核减 1 本总藏量与可借数量。');">
                <input type="hidden" name="action" value="reportDamage">
                <input type="hidden" name="bookId" value="${b.bookId}">
                <button type="submit">损坏</button>
            </form>
        </td>
    </tr>
    </c:forEach>
</table>
<p><a href="${ctx}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
