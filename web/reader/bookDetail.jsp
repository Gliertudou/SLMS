<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:if test="${empty book}">
    <c:redirect url="/reader/books"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书详情 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.7">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.7"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.7"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>图书详情</h1>
        <p class="sub">查看图书信息、藏量与借阅额度</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <div class="card">
        <div class="detail">
            <div class="detail-cover">
                <div class="book-cover cover-lg cover-g${book.bookId % 6}">
                    <span class="cover-title">${fn:escapeXml(book.title)}</span>
                </div>
            </div>

            <div class="detail-info">
                <h2>
                    ${fn:escapeXml(book.title)}
                    <c:if test="${book.status != 1}"><span class="tag tag-danger">已下架</span></c:if>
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
                <span class="count-num">${book.availableCount}</span>
                <span class="count-label">可借数量</span>
            </div>
            <div class="count-item">
                <span class="count-num">${book.borrowedCount}</span>
                <span class="count-label">在借数量</span>
            </div>
        </div>
    </div>

    <%-- 当前读者额度 --%>
    <c:if test="${not empty quota}">
        <div class="alert alert-info" role="status">
            我的借阅额度：信用分 <strong>${quota.creditScore}</strong>（${quota.levelName}档，最多可借 ${quota.maxBorrow} 本），
            当前在借 <strong>${quota.inUse}</strong> 本，剩余可借 <strong>${quota.available}</strong> 本
        </div>
    </c:if>

    <div class="card">
        <div class="actions">
            <c:choose>
                <c:when test="${book.availableCount == 0}">
                    <form method="post" action="${ctx}/reader/reservation"
                          data-confirm="该书当前可借数量为 0，确认预约排队？">
                        <input type="hidden" name="action" value="reserve"/>
                        <input type="hidden" name="bookId" value="${book.bookId}"/>
                        <button type="submit" class="btn btn-primary">预约该书</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <form method="post" action="${ctx}/reader/borrow" data-confirm="确认借阅该图书？">
                        <input type="hidden" name="bookId" value="${book.bookId}"/>
                        <button type="submit" class="btn btn-primary">借阅该书</button>
                    </form>
                </c:otherwise>
            </c:choose>
            <a class="btn btn-plain" href="${ctx}/reader/books">返回检索</a>
        </div>
    </div>

    <%-- 评分与评论区 --%>
    <div class="card">
        <div class="card-header">
            <h2>读者评价</h2>
            <span class="review-summary">
                <span class="stars stars-lg" style="--pct:${avgRating / 5 * 100}%"></span>
                <span class="review-avg"><fmt:formatNumber value="${avgRating}" pattern="0.0"/></span>
                <span class="review-count">${reviewCount} 条评价</span>
            </span>
        </div>

        <form class="review-form" method="post" action="${ctx}/reader/review">
            <input type="hidden" name="bookId" value="${book.bookId}"/>
            <div class="star-input">
                <span class="star-label">评分</span>
                <div class="star-rating">
                    <input type="radio" id="r5" name="rating" value="5"><label for="r5" title="5星"></label>
                    <input type="radio" id="r4" name="rating" value="4"><label for="r4" title="4星"></label>
                    <input type="radio" id="r3" name="rating" value="3"><label for="r3" title="3星"></label>
                    <input type="radio" id="r2" name="rating" value="2"><label for="r2" title="2星"></label>
                    <input type="radio" id="r1" name="rating" value="1"><label for="r1" title="1星"></label>
                </div>
            </div>
            <textarea class="input" name="content" rows="3" placeholder="分享你的阅读感受（选填，最多500字）"></textarea>
            <div class="review-form-foot">
                <button type="submit" class="btn btn-primary">发表评价</button>
            </div>
        </form>

        <div class="review-list">
            <c:choose>
                <c:when test="${empty reviewList}">
                    <div class="empty">暂无评价，快来抢沙发～</div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="rv" items="${reviewList}">
                        <div class="review-item">
                            <div class="review-head">
                                <span class="review-author">${fn:escapeXml(rv.readerName)}</span>
                                <span class="stars" style="--pct:${rv.rating / 5 * 100}%"></span>
                            </div>
                            <c:if test="${not empty rv.content}">
                                <p class="review-content">${fn:escapeXml(rv.content)}</p>
                            </c:if>
                            <span class="review-time"><fmt:formatDate value="${rv.createTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</main>
</div>
</body>
</html>
