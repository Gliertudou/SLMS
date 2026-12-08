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
    <title>我的罚金 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.0">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.0"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>我的罚金</h1>
        <p class="sub">查看并缴纳你的图书罚金</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <div class="card">
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>关联图书</th>
                    <th>金额（元）</th>
                    <th>原因</th>
                    <th>产生时间</th>
                    <th>缴纳时间</th>
                    <th>状态</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="f" items="${myFines}">
                    <tr>
                        <td>${not empty f.bookTitle ? fn:escapeXml(f.bookTitle) : '—'}</td>
                        <td class="num"><fmt:formatNumber value="${f.amount}" type="number"
                                          minFractionDigits="2" maxFractionDigits="2"/></td>
                        <td>${fn:escapeXml(f.reason)}</td>
                        <td><fmt:formatDate value="${f.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${not empty f.payTime}">
                                    <fmt:formatDate value="${f.payTime}" pattern="yyyy-MM-dd HH:mm"/>
                                </c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${f.status == 1}"><span class="tag tag-danger">未缴纳</span></c:when>
                                <c:otherwise><span class="tag tag-ok">已缴纳</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="ops">
                            <c:if test="${f.status == 1}">
                                <button type="button" class="btn btn-primary btn-sm qr-pay-btn"
                                        data-fine-id="${f.fineId}"
                                        data-amount="<fmt:formatNumber value="${f.amount}" type="number"
                                                                      minFractionDigits="2" maxFractionDigits="2"/>">
                                    缴纳
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty myFines}">
                    <tr>
                        <td colspan="7" class="empty">暂无罚金记录</td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
</div>

<%-- 扫码支付弹窗（模拟支付） --%>
<div class="modal-mask" id="payModal" hidden>
    <div class="modal-card">
        <div class="modal-head">
            <h3>扫码支付</h3>
            <button type="button" class="modal-close" id="payClose" aria-label="关闭">×</button>
        </div>
        <p class="modal-amount">应缴金额：<strong id="payAmount">0.00</strong> 元</p>
        <div class="qr-box">
            <span class="qr-crop">
                <img class="qr-img-dark" src="${ctx}/二维码/二维码1.png" alt="支付二维码（暗色）">
                <img class="qr-img-light" src="${ctx}/二维码/二维码2.png" alt="支付二维码（亮色）">
            </span>
        </div>
        <p class="qr-hint">请使用手机扫码完成支付</p>
        <form method="post" action="${ctx}/reader/fine" id="payForm">
            <input type="hidden" name="action" value="pay"/>
            <input type="hidden" name="fineId" id="payFineId" value=""/>
            <button type="submit" class="btn btn-primary btn-block">（已完成支付）</button>
        </form>
    </div>
</div>

<script>
    /* 打开/关闭扫码支付弹窗 */
    (function () {
        var modal = document.getElementById('payModal');
        var fineIdInput = document.getElementById('payFineId');
        var amountEl = document.getElementById('payAmount');

        function open(fineId, amount) {
            fineIdInput.value = fineId;
            amountEl.textContent = amount;
            modal.hidden = false;
        }

        function close() {
            modal.hidden = true;
        }

        // 表格中每一行的「缴纳」按钮
        var buttons = document.querySelectorAll('.qr-pay-btn');
        for (var i = 0; i < buttons.length; i++) {
            buttons[i].addEventListener('click', function () {
                open(this.getAttribute('data-fine-id'), this.getAttribute('data-amount'));
            });
        }

        document.getElementById('payClose').addEventListener('click', close);
        // 点击遮罩空白处也可关闭
        modal.addEventListener('click', function (e) {
            if (e.target === modal) {
                close();
            }
        });
    })();
</script>
</body>
</html>
