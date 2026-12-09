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
    <title>信用分流水 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.8">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.8"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>信用分流水</h1>
        <p class="sub">查看信用分变动与借阅额度</p>
    </div>

    <c:if test="${not empty quota}">
        <div class="card">
            <div class="counts">
                <div class="count-item">
                    <span class="count-num">${quota.creditScore}</span>
                    <span class="count-label">当前信用分（${quota.levelName}档）</span>
                </div>
                <div class="count-item">
                    <span class="count-num">${quota.maxBorrow}</span>
                    <span class="count-label">基础额度（最多可借）</span>
                </div>
                <div class="count-item">
                    <span class="count-num">${quota.available}</span>
                    <span class="count-label">当前可用额度（剩余可借）</span>
                </div>
                <div class="count-item">
                    <span class="count-num">${quota.inUse}</span>
                    <span class="count-label">当前在借</span>
                </div>
            </div>
        </div>

        <%-- 账号状态提示：冻结/解冻规则人性化说明 --%>
        <c:if test="${quota.status == 0}">
            <div class="credit-banner credit-banner-frozen">
                <span class="credit-banner-ico">⚠</span>
                <div class="credit-banner-body">
                    <strong>您的账号已被冻结（暂停借阅）</strong>
                    <p>信用分低于 60 分时系统会自动冻结账号。当前信用分 <b>${quota.creditScore}</b>，
                        达到 <b>60 分</b> 后将自动解冻。您可通过申诉免除罚金、按时归还等方式恢复信用。</p>
                </div>
            </div>
        </c:if>
        <c:if test="${quota.status == 2}">
            <div class="credit-banner credit-banner-cancel">
                <span class="credit-banner-ico">✕</span>
                <div class="credit-banner-body">
                    <strong>该账号已注销</strong>
                    <p>已注销的账号无法借阅图书，如需恢复请联系图书馆管理员。</p>
                </div>
            </div>
        </c:if>
        <c:if test="${quota.status == 1 and quota.creditScore < 60}">
            <div class="credit-banner credit-banner-warn">
                <span class="credit-banner-ico">!</span>
                <div class="credit-banner-body">
                    <strong>信用分偏低</strong>
                    <p>当前信用分 <b>${quota.creditScore}</b>，已低于 60 分警戒线，请及时修复信用，
                        以免账号被冻结。借阅每册 +1 分，申诉通过可回补扣分。</p>
                </div>
            </div>
        </c:if>
    </c:if>

    <div class="card">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>时间</th>
                    <th>变动值</th>
                    <th>变动后信用分</th>
                    <th>原因</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="log" items="${creditLogs}">
                    <tr>
                        <td><fmt:formatDate value="${log.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${log.changeValue > 0}"><span class="tag tag-ok">+${log.changeValue}</span></c:when>
                                <c:when test="${log.changeValue < 0}"><span class="tag tag-danger">${log.changeValue}</span></c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose>
                        </td>
                        <td>${log.creditAfter}</td>
                        <td>${fn:escapeXml(log.reason)}</td>
                    </tr>
                </c:forEach>
                <c:if test="${empty creditLogs}">
                    <tr>
                        <td colspan="4" class="empty">暂无信用分变动记录</td>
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
