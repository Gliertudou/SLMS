<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>借还柜台 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.1">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.1"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.1"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>借还柜台</h1>
        <p class="sub">柜台代借与代还操作</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-err" role="alert">${msg}</div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>柜台代借（凭卡号）</h2></div>
        <form class="form-inline" action="${ctx}/admin/counter" method="post">
            <input type="hidden" name="action" value="borrow">
            <label for="cardNo">读者卡号</label>
            <input class="input" type="text" id="cardNo" name="cardNo" required>
            <label for="isbn">图书ISBN</label>
            <input class="input" type="text" id="isbn" name="isbn" required>
            <button class="btn btn-primary" type="submit">借出</button>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>柜台代还（凭ISBN）</h2></div>
        <form class="form-inline" action="${ctx}/admin/counter" method="get">
            <label for="returnIsbn">图书ISBN</label>
            <input class="input" type="text" id="returnIsbn" name="isbn" value="${returnIsbn}" required>
            <button class="btn btn-primary" type="submit">查询在借记录</button>
        </form>
    </div>

    <c:if test="${returnList != null}">
    <div class="card">
        <div class="card-header"><h2>「${returnIsbn}」的在借记录（${returnList.size()} 条）</h2></div>
        <c:if test="${empty returnList}">
            <p class="empty">暂无在借记录。</p>
        </c:if>
        <c:if test="${not empty returnList}">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>书名</th><th>读者</th><th>借出时间</th><th>应还时间</th><th>状态</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${returnList}" var="br">
                <tr>
                    <td>${br.bookTitle}</td>
                    <td>${br.readerName}</td>
                    <td><fmt:formatDate value="${br.borrowDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td><fmt:formatDate value="${br.dueDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${br.status == 3}"><span class="tag tag-danger">逾期未还</span></c:when>
                            <c:otherwise><span class="tag tag-info">借出</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <form method="post" action="${ctx}/admin/counter" data-confirm="确认归还该书？">
                            <input type="hidden" name="action" value="return">
                            <input type="hidden" name="borrowId" value="${br.borrowId}">
                            <input type="hidden" name="returnIsbn" value="${returnIsbn}">
                            <button class="btn btn-plain btn-sm" type="submit">还书</button>
                        </form>
                        <form method="post" action="${ctx}/admin/counter" data-confirm="确认登记遗失并生成赔偿罚金？将核减该复本库存。">
                            <input type="hidden" name="action" value="reportLoss">
                            <input type="hidden" name="borrowId" value="${br.borrowId}">
                            <input type="hidden" name="returnIsbn" value="${returnIsbn}">
                            <label for="amount-${br.borrowId}">赔偿金额</label>
                            <input class="input" type="number" id="amount-${br.borrowId}" name="amount" min="0.01" step="0.01" required>
                            <button class="btn btn-danger btn-sm" type="submit">遗失赔偿</button>
                        </form>
                    </td>
                </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        </c:if>
    </div>
    </c:if>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
