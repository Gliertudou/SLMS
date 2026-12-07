<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>统计报表（柱状图） - 广州理工学院图书馆借阅管理系统</title>
    <style>
        .chart-wrap { margin: 16px 0; padding: 12px 16px; border: 1px solid #ddd; background: #fff; }
        .chart { display: flex; align-items: flex-end; gap: 18px; padding: 12px 8px 0;
                 height: 260px; border-bottom: 2px solid #555; overflow-x: auto; }
        .group { display: flex; flex-direction: column; align-items: center; justify-content: flex-end;
                 height: 100%; flex: 0 0 auto; }
        .bars { display: flex; align-items: flex-end; gap: 4px; }
        .bar { width: 22px; height: 0; background: #1f4e79; }
        .bar.c2 { background: #e67e22; }
        .bar.c3 { background: #27ae60; }
        .xlabel { margin-top: 6px; font-size: 11px; color: #555; max-width: 90px;
                  word-break: break-all; text-align: center; }
        .legend { margin: 0 0 6px; font-size: 12px; color: #555; }
        .legend i { display: inline-block; width: 12px; height: 12px; margin: 0 4px 0 12px; }
    </style>
</head>
<body>
<h2>统计报表（柱状图）</h2>
<p>
    <a href="${ctx}/admin/statistics">表格视图</a> |
    <a href="${ctx}/admin/index.jsp">返回后台首页</a>
</p>

<h3>一、图书藏量与在借量对比</h3>
<div class="chart-wrap">
    <div class="legend">
        藏量：<i style="background:#1f4e79"></i>　在借量：<i style="background:#e67e22"></i>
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

<h3>二、按日借还量</h3>
<div class="chart-wrap">
    <div class="legend">
        借出量：<i style="background:#1f4e79"></i>　归还量：<i style="background:#27ae60"></i>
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
            el.innerHTML = '<p style="color:#888;">暂无数据</p>';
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
</body>
</html>
