<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>修改日志 - 广州理工学院图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/app.css?v=3.8">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.8"></script>
    <style>
        /* 本页局部样式：筛选控件尽量同排；字段名与时间不折行 */
        .form-inline.cl-filter select.input { flex: 0 0 150px; min-width: 120px; }
        .form-inline.cl-filter input.input { flex: 0 1 190px; min-width: 140px; }
        .cl-table td:first-child, .cl-table td:nth-child(2) { white-space: nowrap; }
    </style>
</head>
<body>
<%@ include file="/common/admin-nav.jsp" %>
    <div class="page-head">
        <h1>数据库修改日志</h1>
        <p class="sub">由 11 张基表上的 33 个触发器写入，读者端与后台的增删改都会留痕；共 ${pageBean.totalCount} 条，当前第 ${pageBean.pageNo}/${pageBean.totalPages} 页</p>
    </div>

    <div class="card">
        <div class="card-header"><h2>操作汇总（全库，不受下方筛选影响）</h2></div>
        <div class="detail">
            <span class="tag tag-ok">INSERT ${opStat['INSERT']}</span>
            <span class="tag tag-warn">UPDATE ${opStat['UPDATE']}</span>
            <span class="tag tag-danger">DELETE ${opStat['DELETE']}</span>
            <span class="tag tag-muted">合计 ${opStat['INSERT'] + opStat['UPDATE'] + opStat['DELETE']} 条</span>
        </div>
    </div>

    <c:if test="${not empty detail}">
    <div class="card">
        <div class="card-header"><h2>修改详情　#${detail.logId}</h2></div>
        <div class="detail">
            <span class="tag tag-info">表 ${detail.tableName}</span>
            <c:choose>
                <c:when test="${detail.operation eq 'INSERT'}"><span class="tag tag-ok">INSERT 新增</span></c:when>
                <c:when test="${detail.operation eq 'UPDATE'}"><span class="tag tag-warn">UPDATE 修改</span></c:when>
                <c:otherwise><span class="tag tag-danger">DELETE 删除</span></c:otherwise>
            </c:choose>
            <span class="tag tag-muted">主键 ${detail.rowPk}</span>
            <span class="tag tag-muted">操作者 ${detail.actor}</span>
            <span class="tag tag-muted">来源端 ${detail.actorSide}</span>
            <span class="tag tag-muted">时间 ${detail.changeTimeText}</span>
        </div>
        <div class="table-wrap">
            <table class="list cl-table">
                <thead>
                <tr><th>字段</th><th>修改前</th><th>修改后</th><th>状态</th></tr>
                </thead>
                <tbody>
                <c:forEach items="${diffs}" var="d">
                <tr>
                    <td>${d.field}</td>
                    <td>
                        <c:choose>
                            <c:when test="${empty d.oldValue}"><span class="tag tag-muted">NULL</span></c:when>
                            <c:otherwise><c:out value="${d.oldValue}"/></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${empty d.newValue}"><span class="tag tag-muted">NULL</span></c:when>
                            <c:otherwise><c:out value="${d.newValue}"/></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${d.status eq '新增'}"><span class="tag tag-ok">新增</span></c:when>
                            <c:when test="${d.status eq '删除'}"><span class="tag tag-danger">删除</span></c:when>
                            <c:when test="${d.status eq '修改'}"><span class="tag tag-warn">修改</span></c:when>
                            <c:otherwise><span class="tag tag-muted">未变</span></c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        <div class="actions">
            <a class="btn btn-plain" href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${pageBean.pageNo}">关闭详情</a>
        </div>
    </div>
    </c:if>

    <div class="card">
        <div class="card-header"><h2>组合查询</h2></div>
        <form class="form-inline cl-filter" action="${ctx}/admin/changeLog" method="get">
            <label for="table">表名</label>
            <select class="input" id="table" name="table">
                <option value="">全部表</option>
                <c:forEach items="${tables}" var="t">
                    <option value="${t}" ${t eq table ? 'selected' : ''}>${t}</option>
                </c:forEach>
            </select>
            <label for="operation">操作</label>
            <select class="input" id="operation" name="operation">
                <option value="">全部</option>
                <option value="INSERT" ${operation eq 'INSERT' ? 'selected' : ''}>INSERT 新增</option>
                <option value="UPDATE" ${operation eq 'UPDATE' ? 'selected' : ''}>UPDATE 修改</option>
                <option value="DELETE" ${operation eq 'DELETE' ? 'selected' : ''}>DELETE 删除</option>
            </select>
            <label for="side">来源端</label>
            <select class="input" id="side" name="side">
                <option value="">全部</option>
                <option value="reader" ${side eq 'reader' ? 'selected' : ''}>读者端</option>
                <option value="admin" ${side eq 'admin' ? 'selected' : ''}>管理端</option>
                <option value="system" ${side eq 'system' ? 'selected' : ''}>系统 / 脚本</option>
            </select>
            <label for="actor">操作者</label>
            <input class="input" type="text" id="actor" name="actor" placeholder="如 R10001 或 admin" value="${actor}">
            <button class="btn btn-primary" type="submit">查询</button>
            <a class="btn btn-plain" href="${ctx}/admin/changeLog">显示全部</a>
        </form>
    </div>

    <div class="card">
        <div class="card-header"><h2>修改记录</h2></div>
        <div class="table-wrap">
            <table class="list cl-table">
                <thead>
                <tr>
                    <th>ID</th><th>时间</th><th>表</th><th>操作</th><th>主键</th>
                    <th>操作者</th><th>来源端</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${pageBean.list}" var="log">
                <tr>
                    <td>${log.logId}</td>
                    <td>${log.changeTimeText}</td>
                    <td>${log.tableName}</td>
                    <td>
                        <c:choose>
                            <c:when test="${log.operation eq 'INSERT'}"><span class="tag tag-ok">INSERT</span></c:when>
                            <c:when test="${log.operation eq 'UPDATE'}"><span class="tag tag-warn">UPDATE</span></c:when>
                            <c:otherwise><span class="tag tag-danger">DELETE</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="num">${log.rowPk}</td>
                    <td>${log.actor}</td>
                    <td>
                        <c:choose>
                            <c:when test="${log.actorSide eq 'reader'}"><span class="tag tag-info">读者端</span></c:when>
                            <c:when test="${log.actorSide eq 'admin'}"><span class="tag tag-info">管理端</span></c:when>
                            <c:otherwise><span class="tag tag-muted">系统</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="ops">
                        <a class="btn btn-plain btn-sm" href="${ctx}/admin/changeLog?id=${log.logId}&amp;table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${pageBean.pageNo}">查看</a>
                    </td>
                </tr>
                </c:forEach>
                <c:if test="${empty pageBean.list}">
                    <tr><td colspan="8" class="empty">暂无修改记录（执行一次借还或后台编辑后即会出现）</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>

        <c:if test="${pageBean.totalCount > 0}">
        <nav class="pager" aria-label="分页">
            <c:if test="${pageBean.hasPrev}">
                <a href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=1">首页</a>
                <a href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${pageBean.prevPage}">上一页</a>
            </c:if>
            <c:forEach var="p" begin="${pageBean.startPage}" end="${pageBean.endPage}">
                <c:choose>
                    <c:when test="${p == pageBean.pageNo}"><span class="current">${p}</span></c:when>
                    <c:otherwise><a href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${p}">${p}</a></c:otherwise>
                </c:choose>
            </c:forEach>
            <c:if test="${pageBean.hasNext}">
                <a href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${pageBean.nextPage}">下一页</a>
                <a href="${ctx}/admin/changeLog?table=${table}&amp;operation=${operation}&amp;side=${side}&amp;actor=${actor}&amp;page=${pageBean.totalPages}">末页</a>
            </c:if>
        </nav>
        </c:if>
    </div>

    <div class="actions">
        <a class="btn btn-plain" href="${ctx}/admin/home">返回后台首页</a>
    </div>
</main>
</div>
</body>
</html>
