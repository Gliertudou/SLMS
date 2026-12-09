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
    <title>申诉管理 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.6">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.6"></script>
    <script src="${pageContext.request.contextPath}/js/confirm.js?v=3.6"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>申诉管理</h1>
        <p class="sub">查看并处理读者的罚金申诉</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert alert-ok" role="alert">${fn:escapeXml(msg)}</div>
        <c:remove var="msg" scope="session"/>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>申诉列表</h2></div>
        <form class="form-inline" action="${ctx}/admin/appealManage" method="get">
            <label for="status">状态</label>
            <select class="input" id="status" name="status">
                <option value="">全部</option>
                <option value="0" ${status == 0 ? 'selected' : ''}>待处理</option>
                <option value="1" ${status == 1 ? 'selected' : ''}>已通过</option>
                <option value="2" ${status == 2 ? 'selected' : ''}>已驳回</option>
            </select>
            <button class="btn btn-primary" type="submit">筛选</button>
            <a class="btn btn-plain" href="${ctx}/admin/appealManage">全部</a>
        </form>
        <div class="table-wrap">
            <table class="list">
                <thead>
                <tr>
                    <th>ID</th><th>读者</th><th>罚金金额（元）</th><th>罚金原因</th>
                    <th>申诉理由</th><th>状态</th><th>提交时间</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${appealList}" var="a">
                <tr>
                    <td>${a.appealId}</td>
                    <td>${fn:escapeXml(a.readerName)}</td>
                    <td class="num">${a.fineAmount}</td>
                    <td>${fn:escapeXml(a.fineReason)}</td>
                    <td>${fn:escapeXml(a.reason)}</td>
                    <td>
                        <c:choose>
                            <c:when test="${a.status == 0}"><span class="tag tag-warn">待处理</span></c:when>
                            <c:when test="${a.status == 1}"><span class="tag tag-ok">已通过</span></c:when>
                            <c:otherwise><span class="tag tag-danger">已驳回</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td><fmt:formatDate value="${a.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td class="ops">
                        <c:if test="${a.status == 0}">
                            <button type="button" class="btn btn-primary btn-sm appeal-handle-btn"
                                    data-appeal-id="${a.appealId}"
                                    data-approve="1">通过</button>
                            <button type="button" class="btn btn-plain btn-sm appeal-handle-btn"
                                    data-appeal-id="${a.appealId}"
                                    data-approve="0">驳回</button>
                        </c:if>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty appealList}">
                    <tr><td colspan="8" class="empty">暂无申诉记录</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <%-- 处理申诉弹窗 --%>
    <div class="modal-mask" id="handleModal" hidden>
        <div class="modal-card">
            <div class="modal-head">
                <h3 id="handleTitle">处理申诉</h3>
                <button type="button" class="modal-close" id="handleClose" aria-label="关闭">×</button>
            </div>
            <form method="post" action="${ctx}/admin/appealManage" id="handleForm">
                <input type="hidden" name="action" value="handle"/>
                <input type="hidden" name="appealId" id="handleAppealId" value=""/>
                <input type="hidden" name="approve" id="handleApprove" value=""/>
                <label for="handleNote" class="form-label">处理意见</label>
                <textarea class="input" id="handleNote" name="note" rows="4" maxlength="200"
                          placeholder="请填写处理意见" required></textarea>
                <button type="submit" class="btn btn-primary btn-block" id="handleSubmit">确认处理</button>
            </form>
        </div>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>
</main>
</div>

<script>
    (function () {
        var modal = document.getElementById('handleModal');
        var appealIdInput = document.getElementById('handleAppealId');
        var approveInput = document.getElementById('handleApprove');
        var titleEl = document.getElementById('handleTitle');
        var submitBtn = document.getElementById('handleSubmit');

        function open(appealId, approve) {
            appealIdInput.value = appealId;
            approveInput.value = approve;
            if (approve === '1') {
                titleEl.textContent = '通过申诉（免除罚金）';
                submitBtn.textContent = '确认通过';
            } else {
                titleEl.textContent = '驳回申诉';
                submitBtn.textContent = '确认驳回';
            }
            modal.hidden = false;
        }

        function close() {
            modal.hidden = true;
        }

        var buttons = document.querySelectorAll('.appeal-handle-btn');
        for (var i = 0; i < buttons.length; i++) {
            buttons[i].addEventListener('click', function () {
                open(this.getAttribute('data-appeal-id'), this.getAttribute('data-approve'));
            });
        }

        document.getElementById('handleClose').addEventListener('click', close);
        modal.addEventListener('click', function (e) {
            if (e.target === modal) {
                close();
            }
        });
    })();
</script>
</body>
</html>
