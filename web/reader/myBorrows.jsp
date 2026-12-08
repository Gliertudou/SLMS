<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:if test="${empty pageBean}">
    <c:redirect url="/reader/myborrows"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的借阅 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.0">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.0"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.0"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>我的借阅</h1>
        <p class="sub">共 ${pageBean.totalCount} 条记录，每页 ${pageBean.pageSize} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <c:if test="${not empty quota}">
        <div class="alert alert-info" role="status">
            信用分 <strong>${quota.creditScore}</strong>（${quota.levelName}档，最多可借 ${quota.maxBorrow} 本），
            当前在借 <strong>${quota.inUse}</strong> 本，剩余额度 <strong>${quota.available}</strong> 本
        </div>
    </c:if>

    <div class="card">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>书名</th>
                    <th>ISBN</th>
                    <th>借出日期</th>
                    <th>应还日期</th>
                    <th>归还日期</th>
                    <th>续借</th>
                    <th>状态</th>
                    <th>逾期 / 罚金</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="item" items="${pageBean.list}">
                    <tr>
                        <td>
                            <a href="${ctx}/reader/book?id=${item.record.bookId}">${fn:escapeXml(item.record.bookTitle)}</a>
                        </td>
                        <td>${fn:escapeXml(item.record.isbn)}</td>
                        <td><fmt:formatDate value="${item.record.borrowDate}" pattern="yyyy-MM-dd"/></td>
                        <td><fmt:formatDate value="${item.record.dueDate}" pattern="yyyy-MM-dd"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty item.record.returnDate}">
                                    <fmt:formatDate value="${item.record.returnDate}" pattern="yyyy-MM-dd"/>
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </td>
                        <td>${item.record.renewCount} 次</td>
                        <td>
                            <c:choose>
                                <c:when test="${item.returned}"><span class="tag tag-ok">已归还</span></c:when>
                                <c:when test="${item.overdueDays > 0}"><span class="tag tag-danger">逾期未还</span></c:when>
                                <c:otherwise><span class="tag tag-info">借出中</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${item.overdueDays > 0}">
                                    <span class="tag tag-danger">逾期 ${item.overdueDays} 天</span><br/>
                                    <c:choose>
                                        <c:when test="${item.returned}">罚金</c:when>
                                        <c:otherwise>预计罚金</c:otherwise>
                                    </c:choose>
                                    <fmt:formatNumber value="${item.fine}" type="number"
                                                      minFractionDigits="2" maxFractionDigits="2"/> 元
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </td>
                        <td class="ops">
                            <c:if test="${not item.returned}">
                                <form method="post" action="${ctx}/reader/return"
                                      data-confirm="确认归还该图书？逾期将按阶梯规则产生罚金。">
                                    <input type="hidden" name="borrowId" value="${item.record.borrowId}"/>
                                    <button type="submit" class="btn btn-primary btn-sm">还书</button>
                                </form>
                            </c:if>

                            <c:choose>
                                <c:when test="${item.renewAllowed}">
                                    <form method="post" action="${ctx}/reader/renew"
                                          data-confirm="确认续借该图书？将在原到期日基础上延长。">
                                        <input type="hidden" name="borrowId" value="${item.record.borrowId}"/>
                                        <button type="submit" class="btn btn-plain btn-sm">续借</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <button type="button" class="btn btn-plain btn-sm" disabled
                                            title="${fn:escapeXml(item.renewHint)}">续借</button>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pageBean.list}">
                    <tr>
                        <td colspan="9" class="empty">暂无借阅记录，去<a href="${ctx}/reader/books">图书检索</a>看看</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>

        <c:url var="baseUrl" value="/reader/myborrows"/>
        <c:if test="${pageBean.totalCount > 0}">
            <div class="pager" role="navigation" aria-label="分页">
                <span class="total">共 ${pageBean.totalPages} 页</span>

                <c:choose>
                    <c:when test="${pageBean.hasPrev}">
                        <a href="${baseUrl}?page=1">首页</a>
                        <a href="${baseUrl}?page=${pageBean.prevPage}">上一页</a>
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
                            <a href="${baseUrl}?page=${p}">${p}</a>
                        </c:otherwise>
                    </c:choose>
                </c:forEach>

                <c:choose>
                    <c:when test="${pageBean.hasNext}">
                        <a href="${baseUrl}?page=${pageBean.nextPage}">下一页</a>
                        <a href="${baseUrl}?page=${pageBean.totalPages}">末页</a>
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
