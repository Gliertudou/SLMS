<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${ctx}"/>
<%-- 公告列表：优先使用 Servlet 传入的数据，缺失时由本页直接加载 --%>
<jsp:useBean id="noticeBean" class="com.gzlg.slms.service.impl.NoticeServiceImpl" scope="page"/>
<c:if test="${empty noticeList}">
    <c:set var="noticeList" value="${noticeBean.listAll()}"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${fn:escapeXml(notice.title)} - 图书馆管理规则公告</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.0">
    <style>
        body { min-height: 100vh; }
        .notice-page {
            max-width: 1080px;
            margin: 0 auto;
            padding: 24px 20px 80px;
        }
        .notice-topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: var(--s-3);
            margin-bottom: 28px;
        }
        .notice-top-actions {
            display: flex;
            align-items: center;
            gap: var(--s-2);
        }

        /* 左正文 + 右公告列表 */
        .notice-layout {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 300px;
            gap: var(--s-5);
            align-items: start;
        }

        .notice-article {
            padding: 44px 48px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-lg);
            background: var(--glass-bg);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
            /* 切换公告时，正文用「侧边栏同款」的横移淡入动效，替代整页蒙版 */
            animation: notice-article-in var(--dur-slow, .36s) var(--ease) both;
        }
        @keyframes notice-article-in {
            from { opacity: 0; transform: translateX(16px); }
            to   { opacity: 1; transform: translateX(0); }
        }
        @media (prefers-reduced-motion: reduce) {
            .notice-article { animation: none; }
        }
        .notice-article .cat {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 3px 12px;
            border: 1px solid rgba(157, 253, 0, .35);
            border-radius: var(--r-pill);
            background: var(--accent-soft);
            color: var(--brand-amber);
            font-size: 12px;
            font-weight: 600;
        }
        .notice-article h1 {
            font-size: clamp(26px, 4vw, 36px);
            font-weight: 700;
            line-height: 1.3;
            margin: 18px 0 12px;
            color: var(--text-pure);
        }
        .notice-article .meta {
            display: flex;
            align-items: center;
            gap: 6px;
            padding-bottom: 24px;
            margin-bottom: 28px;
            border-bottom: 1px solid var(--glass-border);
            color: var(--text-3);
            font-size: 13px;
        }
        .notice-article .meta svg { width: 15px; height: 15px; }

        .notice-body {
            color: var(--text-secondary);
            font-size: 15px;
            line-height: 1.9;
            white-space: pre-line;   /* 保留正文换行，逐条展示 */
        }
        .notice-body p { margin: 0 0 14px; }

        /* 右侧公告列表 */
        .notice-side {
            position: sticky;
            top: 24px;
            padding: 20px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-lg);
            background: var(--glass-bg);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
        }
        .notice-side h2 {
            display: flex;
            align-items: center;
            gap: 8px;
            margin: 0 0 14px;
            font-size: 15px;
            font-weight: 600;
            color: var(--text-pure);
        }
        .notice-side h2 svg { width: 16px; height: 16px; color: var(--brand-amber); }
        .notice-side-list {
            list-style: none;
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
            gap: 2px;
        }
        .notice-side-list a {
            display: block;
            padding: 10px 12px;
            border-left: 2px solid transparent;
            border-radius: 10px;
            color: var(--text-secondary);
            font-size: 13px;
            line-height: 1.5;
            text-decoration: none;
            transition: background var(--dur) var(--ease), color var(--dur) var(--ease);
        }
        .notice-side-list a:hover {
            background: rgba(255, 255, 255, .05);
            color: var(--text-pure);
            text-decoration: none;
        }
        .notice-side-list a.active {
            background: var(--accent-soft);
            border-left-color: var(--brand-amber);
            color: var(--brand-amber);
        }
        .notice-side-list time {
            display: block;
            margin-top: 4px;
            font-size: 11px;
            color: var(--text-3);
        }

        @media (max-width: 900px) {
            .notice-layout { grid-template-columns: 1fr; }
            .notice-side { position: static; order: 2; }
        }
        @media (max-width: 640px) {
            .notice-article { padding: 28px 22px; }
        }
    </style>
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.0"></script>
</head>
<body>
    <div class="notice-page">
        <div class="notice-topbar">
            <a class="btn btn-plain btn-sm" href="${ctx}/">
                <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/></svg>
                返回平台首页
            </a>
            <div class="notice-top-actions">
                <button class="btn btn-plain btn-sm theme-toggle" type="button" data-theme-toggle aria-pressed="false" title="切换到亮色模式">
                    <svg class="ico-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
                    <svg class="ico-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></svg>
                </button>
                <a class="btn btn-plain btn-sm" href="${ctx}/#notice">
                    查看全部公告
                </a>
            </div>
        </div>

        <div class="notice-layout">
            <article class="notice-article">
                <span class="cat">${fn:escapeXml(notice.category)}</span>
                <h1>${fn:escapeXml(notice.title)}</h1>
                <div class="meta">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                    发布于 <fmt:formatDate value="${notice.publishTime}" pattern="yyyy-MM-dd HH:mm"/>
                </div>
                <div class="notice-body">${fn:escapeXml(notice.content)}</div>
            </article>

            <%-- 右侧公告列表（当前公告高亮） --%>
            <aside class="notice-side">
                <h2>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="8" y1="6" x2="21" y2="6"/><line x1="8" y1="12" x2="21" y2="12"/><line x1="8" y1="18" x2="21" y2="18"/><line x1="3" y1="6" x2="3.01" y2="6"/><line x1="3" y1="12" x2="3.01" y2="12"/><line x1="3" y1="18" x2="3.01" y2="18"/></svg>
                    公告列表
                </h2>
                <ul class="notice-side-list">
                    <c:forEach var="n" items="${noticeList}">
                        <li>
                            <a href="${ctx}/notice?id=${n.noticeId}"
                               data-skip-transition
                               class="${n.noticeId == notice.noticeId ? 'active' : ''}">
                                ${fn:escapeXml(n.title)}
                                <time><fmt:formatDate value="${n.publishTime}" pattern="yyyy-MM-dd"/></time>
                            </a>
                        </li>
                    </c:forEach>
                </ul>
            </aside>
        </div>
    </div>
</body>
</html>
