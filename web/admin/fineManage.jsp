<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>罚金管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>罚金管理</h1>
        <p class="sub">登记罚金，查看与核销读者罚金</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-ok" role="alert">${msg}</div>
        <c:remove var="msg" scope="session"/>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>登记罚金</h2></div>
        <form class="form-inline" action="${ctx}/admin/fineManage" method="post">
            <input type="hidden" name="action" value="add">
            <label for="readerId">读者</label>
            <select class="input" id="readerId" name="readerId" required>
                <option value="">-- 请选择读者 --</option>
                <c:forEach items="${readerList}" var="r">
                    <option value="${r.readerId}">${r.name}（${r.cardNo}）</option>
                </c:forEach>
            </select>
            <label for="amount">金额（元）</label>
            <input class="input" type="number" id="amount" name="amount" step="0.01" min="0.01" required>
            <label for="reason">原因</label>
            <input class="input" type="text" id="reason" name="reason" required placeholder="如：图书损坏赔偿">
            <button class="btn btn-primary" type="submit">登记</button>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>罚金列表</h2></div>
        <form class="form-inline" action="${ctx}/admin/fineManage" method="get">
            <label for="status">状态</label>
            <select class="input" id="status" name="status">
                <option value="">全部</option>
                <option value="1" ${status == 1 ? 'selected' : ''}>未缴</option>
                <option value="2" ${status == 2 ? 'selected' : ''}>已缴</option>
                <option value="3" ${status == 3 ? 'selected' : ''}>已免除</option>
            </select>
            <button class="btn btn-primary" type="submit">筛选</button>
            <a class="btn btn-plain" href="${ctx}/admin/fineManage">全部</a>
        </form>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>读者</th><th>关联图书</th><th>金额（元）</th><th>原因</th>
                    <th>状态</th><th>产生时间</th><th>缴纳时间</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${fineList}" var="f">
                <tr>
                    <td>${f.fineId}</td>
                    <td>${f.readerName}</td>
                    <td>${not empty f.bookTitle ? f.bookTitle : '—'}</td>
                    <td class="num">${f.amount}</td>
                    <td>${f.reason}</td>
                    <td>
                        <c:choose>
                            <c:when test="${f.status == 1}"><span class="tag tag-warn">未缴</span></c:when>
                            <c:when test="${f.status == 2}"><span class="tag tag-ok">已缴</span></c:when>
                            <c:otherwise><span class="tag tag-info">已免除</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td><fmt:formatDate value="${f.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td><fmt:formatDate value="${f.payTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td class="ops">
                        <c:if test="${f.status == 1}">
                            <form method="post" action="${ctx}/admin/fineManage" data-confirm="确认标记该罚金已缴纳？">
                                <input type="hidden" name="action" value="markPaid">
                                <input type="hidden" name="fineId" value="${f.fineId}">
                                <button class="btn btn-plain btn-sm" type="submit">标记已缴</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty fineList}">
                    <tr><td colspan="9" class="empty">暂无罚金记录</td></tr>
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
