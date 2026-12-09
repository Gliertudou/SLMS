<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>读者管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.5">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.5"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.5"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>读者管理</h1>
        <p class="sub">查询读者信息，管理读者冻结、解冻与注销</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-err" role="alert">${msg}</div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>组合查询</h2></div>
        <form class="form-inline" action="${ctx}/admin/readerManage" method="get">
            <label for="cardNo">卡号</label>
            <input class="input" type="text" id="cardNo" name="cardNo" value="${cardNo}">
            <label for="name">姓名</label>
            <input class="input" type="text" id="name" name="name" value="${name}">
            <label for="college">学院</label>
            <input class="input" type="text" id="college" name="college" value="${college}">
            <button class="btn btn-primary" type="submit">查询</button>
            <a class="btn btn-plain" href="${ctx}/admin/readerManage">显示全部</a>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>读者列表</h2></div>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>卡号</th><th>姓名</th><th>性别</th><th>学院</th><th>手机号</th>
                    <th>邮箱</th><th>信用分</th><th>状态</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${readerList}" var="r">
                <tr>
                    <td>${r.readerId}</td>
                    <td>${r.cardNo}</td>
                    <td>${r.name}</td>
                    <td>${r.gender}</td>
                    <td>${r.college}</td>
                    <td>${r.phone}</td>
                    <td>${r.email}</td>
                    <td class="num">${r.creditScore}</td>
                    <td>
                        <c:choose>
                            <c:when test="${r.status == 1}"><span class="tag tag-ok">正常</span></c:when>
                            <c:when test="${r.status == 0}"><span class="tag tag-warn">停借</span></c:when>
                            <c:otherwise><span class="tag tag-muted">注销</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <c:if test="${r.status == 1}">
                            <form method="post" action="${ctx}/admin/readerManage" data-confirm="确认冻结该读者？">
                                <input type="hidden" name="action" value="freeze">
                                <input type="hidden" name="readerId" value="${r.readerId}">
                                <button class="btn btn-plain btn-sm" type="submit">冻结</button>
                            </form>
                        </c:if>
                        <c:if test="${r.status == 0}">
                            <form method="post" action="${ctx}/admin/readerManage" data-confirm="确认解冻该读者？">
                                <input type="hidden" name="action" value="unfreeze">
                                <input type="hidden" name="readerId" value="${r.readerId}">
                                <button class="btn btn-plain btn-sm" type="submit">解冻</button>
                            </form>
                        </c:if>
                        <c:if test="${r.status != 2}">
                            <form method="post" action="${ctx}/admin/readerManage" data-confirm="确认注销该读者？将校验无在借、无未缴罚金。">
                                <input type="hidden" name="action" value="cancel">
                                <input type="hidden" name="readerId" value="${r.readerId}">
                                <button class="btn btn-danger btn-sm" type="submit">注销</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty readerList}">
                    <tr><td colspan="10" class="empty">暂无读者数据</td></tr>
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
