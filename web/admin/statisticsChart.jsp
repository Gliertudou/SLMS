<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>统计报表（柱状图） - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.1">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.1"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>统计报表（柱状图）</h1>
        <p class="sub">图书藏量与借还量的可视化对比</p>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/statistics">表格视图</a>
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>

    <div class="card">
        <div class="card-header"><h2>一、图书藏量与在借量对比</h2></div>
        <div class="chart-legend">
            <span>藏量：<i class="swatch c1"></i></span>
            <span>在借量：<i class="swatch c2"></i></span>
        </div>
        <div class="chart" id="stockChart">
            <c:forEach items="${stockList}" var="b">
            <div class="group" data-v1="${b.totalCopies}" data-v2="${b.borrowedCount}">
                <div class="bars">
                    <div class="bar"></div>
                    <div class="bar c2"></div>
                </div>
                <div class="xlabel">${b.title}</div>
            </div>
            </c:forEach>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><h2>二、按日借还量</h2></div>
        <div class="chart-legend">
            <span>借出量：<i class="swatch c1"></i></span>
            <span>归还量：<i class="swatch c3"></i></span>
        </div>
        <div class="chart" id="dailyChart">
            <c:forEach items="${dailyStat}" var="d">
            <div class="group" data-v1="${d.borrowCount}" data-v2="${d.returnCount}">
                <div class="bars">
                    <div class="bar"></div>
                    <div class="bar c3"></div>
                </div>
                <div class="xlabel">${d.date}</div>
            </div>
            </c:forEach>
        </div>
    </div>

    <script>
        // 柱高度归一化：取该图表两列数值最大值，映射到 200px
        function renderChart(id) {
            var el = document.getElementById(id);
            var groups = el.querySelectorAll('.group');
            if (groups.length === 0) {
                el.innerHTML = '<p class="chart-empty">暂无数据</p>';
                return;
            }
            var max = 1;
            groups.forEach(function (g) {
                var v1 = parseInt(g.getAttribute('data-v1'), 10) || 0;
                var v2 = parseInt(g.getAttribute('data-v2'), 10) || 0;
                max = Math.max(max, v1, v2);
            });
            groups.forEach(function (g) {
                var bars = g.querySelectorAll('.bar');
                var v1 = parseInt(g.getAttribute('data-v1'), 10) || 0;
                var v2 = parseInt(g.getAttribute('data-v2'), 10) || 0;
                bars[0].style.height = Math.round(v1 / max * 200) + 'px';
                bars[1].style.height = Math.round(v2 / max * 200) + 'px';
            });
        }
        renderChart('stockChart');
        renderChart('dailyChart');
    </script>
</main>
</div>
</body>
</html>
