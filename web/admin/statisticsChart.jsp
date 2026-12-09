<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>统计报表（图表） - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.8">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.8"></script>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>统计报表（图表）</h1>
        <p class="sub">图书藏量与借还量的可视化对比、借还趋势折线图</p>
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

    <div class="card">
        <div class="card-header"><h2>三、借还趋势折线图</h2></div>
        <div class="chart-legend">
            <span>借出量：<i class="swatch c1"></i></span>
            <span>归还量：<i class="swatch c3"></i></span>
        </div>
        <div class="line-chart-wrap">
            <svg class="line-chart" id="trendLine" viewBox="0 0 760 320" preserveAspectRatio="none"
                 role="img" aria-label="按日借还量趋势折线图"></svg>
            <div class="line-chart-xlabels" id="trendXLabels"></div>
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

        // ===== 折线图：按日借还量趋势（SVG 动态生成） =====
        (function () {
            var dates = [];
            var borrows = [];
            var returns = [];
            <c:forEach items="${dailyStat}" var="d">
            dates.push('${d.date}');
            borrows.push(${d.borrowCount});
            returns.push(${d.returnCount});
            </c:forEach>

            var svg = document.getElementById('trendLine');
            var xLabels = document.getElementById('trendXLabels');
            if (dates.length === 0) {
                svg.parentNode.innerHTML = '<p class="chart-empty">暂无数据</p>';
                return;
            }

            var W = 760, H = 320;         // 与 viewBox 一致
            var padL = 46, padR = 20, padT = 24, padB = 34;
            var plotW = W - padL - padR;
            var plotH = H - padT - padB;

            // 纵轴最大值（取整到合适的刻度，最小为 1）
            var maxVal = 1;
            borrows.forEach(function (v) { maxVal = Math.max(maxVal, v); });
            returns.forEach(function (v) { maxVal = Math.max(maxVal, v); });
            maxVal = Math.max(1, Math.ceil(maxVal / 5) * 5); // 向上取整到 5 的倍数

            function x(i) {
                return padL + (dates.length === 1 ? plotW / 2 : i / (dates.length - 1) * plotW);
            }
            function y(v) {
                return padT + plotH - (v / maxVal * plotH);
            }

            // 构建折线路径
            function linePath(arr) {
                var d = '';
                for (var i = 0; i < arr.length; i++) {
                    d += (i === 0 ? 'M' : 'L') + x(i).toFixed(1) + ' ' + y(arr[i]).toFixed(1) + ' ';
                }
                return d;
            }

            // 网格线（水平 4 条）
            var grid = document.createElementNS('http://www.w3.org/2000/svg', 'g');
            grid.setAttribute('class', 'line-grid');
            for (var g = 0; g <= 4; g++) {
                var gv = maxVal / 4 * g;
                var gy = padT + plotH - (gv / maxVal * plotH);
                var line = document.createElementNS('http://www.w3.org/2000/svg', 'line');
                line.setAttribute('x1', padL);
                line.setAttribute('x2', W - padR);
                line.setAttribute('y1', gy.toFixed(1));
                line.setAttribute('y2', gy.toFixed(1));
                grid.appendChild(line);
                var txt = document.createElementNS('http://www.w3.org/2000/svg', 'text');
                txt.setAttribute('x', padL - 8);
                txt.setAttribute('y', (gy + 4).toFixed(1));
                txt.setAttribute('class', 'line-axis-label');
                txt.textContent = Math.round(gv);
                grid.appendChild(txt);
            }
            svg.appendChild(grid);

            // 借出量折线（主色）
            var p1 = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            p1.setAttribute('d', linePath(borrows));
            p1.setAttribute('class', 'line-series line-borrow');
            svg.appendChild(p1);

            // 归还量折线（次色）
            var p2 = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            p2.setAttribute('d', linePath(returns));
            p2.setAttribute('class', 'line-series line-return');
            svg.appendChild(p2);

            // 数据点
            function addDots(arr, cls) {
                for (var i = 0; i < arr.length; i++) {
                    var c = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
                    c.setAttribute('cx', x(i).toFixed(1));
                    c.setAttribute('cy', y(arr[i]).toFixed(1));
                    c.setAttribute('r', 3.5);
                    c.setAttribute('class', cls);
                    svg.appendChild(c);
                }
            }
            addDots(borrows, 'line-dot line-dot-borrow');
            addDots(returns, 'line-dot line-dot-return');

            // X 轴日期标签（均匀抽样，避免重叠）
            var step = Math.ceil(dates.length / 8);
            for (var i = 0; i < dates.length; i++) {
                if (i % step !== 0 && i !== dates.length - 1) continue;
                var span = document.createElement('span');
                span.textContent = dates[i];
                span.style.left = (x(i) / W * 100) + '%';
                xLabels.appendChild(span);
            }
        })();
    </script>
</main>
</div>
</body>
</html>
