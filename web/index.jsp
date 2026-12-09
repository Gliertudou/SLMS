<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%-- 通过 useBean 实例化业务层，加载图书管理规则公告列表 --%>
<jsp:useBean id="noticeService" class="com.gzlg.slms.service.impl.NoticeServiceImpl" scope="page"/>
<c:set var="noticeList" value="${noticeService.listAll()}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>智慧图书馆借阅管理系统 · Library as Service</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.5">
    <style>
        /* ===== 落地页专用样式（复用 app.css 设计 token） ===== */
        /* 平滑滚动 + 锚点偏移（sticky 导航栏高度补偿） */
        html { scroll-behavior: smooth; }
        .landing section[id] { scroll-margin-top: 96px; }
        @media (prefers-reduced-motion: reduce) {
            html { scroll-behavior: auto; }
        }
        .landing {
            background:
                radial-gradient(1000px 600px at 50% -10%, rgba(157, 253, 0, .12), transparent 60%),
                radial-gradient(800px 500px at 90% 10%, rgba(10, 132, 255, .10), transparent 55%),
                var(--deep-space);
        }
        .landing::before {
            content: "";
            position: fixed;
            inset: 0;
            z-index: -1;
            background-image:
                linear-gradient(rgba(255, 255, 255, .025) 1px, transparent 1px),
                linear-gradient(90deg, rgba(255, 255, 255, .025) 1px, transparent 1px);
            background-size: 56px 56px;
            -webkit-mask-image: radial-gradient(ellipse 80% 60% at 50% 0%, #000 40%, transparent 100%);
            mask-image: radial-gradient(ellipse 80% 60% at 50% 0%, #000 40%, transparent 100%);
        }

        .landing-nav {
            position: sticky;
            top: 16px;
            z-index: 50;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: var(--s-4);
            max-width: 1080px;
            margin: 16px auto 0;
            padding: 12px 20px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-pill);
            background: rgba(28, 28, 30, .55);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
        }
        .landing-nav .brand {
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 700;
            color: var(--text-pure);
            text-decoration: none;
        }
        .landing-nav .brand .logo {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 30px;
            height: 30px;
            border-radius: 9px;
            background: var(--brand-amber);
            color: #000;
            font-size: 16px;
            box-shadow: 0 0 18px var(--hover-glow);
        }
        .landing-nav .links {
            display: flex;
            align-items: center;
            gap: var(--s-2);
        }
        .landing-nav .links a {
            padding: 8px 16px;
            border-radius: var(--r-pill);
            color: var(--text-secondary);
            font-size: 14px;
            text-decoration: none;
        }
        .landing-nav .links a:hover { background: rgba(255, 255, 255, .06); color: var(--text-pure); }
        .landing-nav .links .gh-link { gap: 6px; }
        .landing-nav .links .gh-link svg { width: 15px; height: 15px; }

        .wrap { max-width: 1080px; margin: 0 auto; padding: 0 24px; }

        /* Hero */
        .hero {
            text-align: center;
            padding: 120px 24px 80px;
        }
        .hero .badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 6px 16px;
            border: 1px solid rgba(157, 253, 0, .3);
            border-radius: var(--r-pill);
            background: rgba(157, 253, 0, .08);
            color: var(--brand-amber);
            font-size: 13px;
            margin-bottom: 28px;
        }
        /* ===== Hero 主标题「文字探照灯」 =====
           两层完全重叠的文字：
             · 底层 .spot-base  → 绿色固定文字（始终可见）
             · 上层 .spot-glare → 浅色文字 + 深色圆形背景
           上层整体被 clip-path 圆形裁切，圆形蒙版跟随鼠标平滑缓动；
           容器为 inline-block，尺寸即文字包围盒 —— 鼠标在文字区域内才生效 */
        .hero h1 {
            font-size: clamp(44px, 8vw, 88px);
            font-weight: 800;
            line-height: 1.02;
            letter-spacing: -.02em;
            margin: 0;
        }
        .spotlight {
            --spot-x: 50%;          /* 光圈圆心 X（JS 写入 px） */
            --spot-y: 50%;          /* 光圈圆心 Y（JS 写入 px） */
            --spot-r: 0px;          /* 光圈半径（JS 写入 px，0 = 收起） */
            position: relative;
            display: inline-block;  /* 收纳为文字大小，鼠标离开即失效 */
        }
        /* 两层文字共用同一排版，保证像素级重叠 */
        .spotlight .spot-layer {
            display: block;
            margin: 0;
            font: inherit;
            line-height: inherit;
            letter-spacing: inherit;
        }
        /* 底层：绿色固定文字 */
        .spotlight .spot-base {
            color: #9DFD00;
        }
        /* 上层：浅色文字，绝对定位与底层完全重合 */
        .spotlight .spot-glare {
            position: absolute;
            inset: 0;
            color: #FFFFFF;
            /* 深色圆形背景：与裁切圆同一圆心、同一半径，跟随鼠标 */
            background: radial-gradient(
                circle var(--spot-r) at var(--spot-x) var(--spot-y),
                rgba(14, 14, 16, .96) 0%,
                rgba(14, 14, 16, .92) 68%,
                rgba(14, 14, 16, 0) 100%
            );
            /* 圆形蒙版裁切：只露出圆内的浅色文字 */
            clip-path: circle(var(--spot-r) at var(--spot-x) var(--spot-y));
            pointer-events: none;   /* 不拦截鼠标事件 */
            will-change: clip-path;
        }
        .hero .zh {
            margin-top: 16px;
            font-size: clamp(20px, 3vw, 28px);
            font-weight: 600;
            color: var(--text-pure);
        }
        .hero .sub {
            max-width: 620px;
            margin: 20px auto 0;
            font-size: 17px;
            line-height: 1.7;
            color: var(--text-secondary);
        }
        .hero .cta {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: var(--s-3);
            flex-wrap: wrap;
            margin-top: 40px;
        }
        .hero .cta .btn { height: 48px; padding: 0 28px; font-size: 16px; }

        /* 核心特性 */
        .section { padding: 72px 0; }
        .section-title {
            text-align: center;
            font-size: clamp(26px, 4vw, 40px);
            font-weight: 700;
            margin-bottom: 12px;
        }
        .section-desc {
            text-align: center;
            color: var(--text-secondary);
            font-size: 16px;
            max-width: 560px;
            margin: 0 auto 48px;
        }
        .feature-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: var(--s-5);
        }
        .feature-card {
            padding: 36px 28px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-lg);
            background: var(--glass-bg);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
            transition: transform var(--dur) var(--ease), border-color var(--dur) var(--ease);
        }
        .feature-card:hover {
            transform: translateY(-6px);
            border-color: rgba(157, 253, 0, .3);
        }
        .feature-card .ico {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 52px;
            height: 52px;
            border-radius: 16px;
            background: var(--accent-soft);
            color: var(--brand-amber);
            margin-bottom: 20px;
        }
        .feature-card .ico svg { width: 26px; height: 26px; }
        .feature-card h3 { font-size: 19px; margin-bottom: 10px; }
        .feature-card p { color: var(--text-secondary); font-size: 14px; line-height: 1.7; margin: 0; }

        /* 详细特性（左右图文） */
        .detail-list { display: flex; flex-direction: column; gap: var(--s-5); }
        .detail-row {
            display: flex;
            align-items: center;
            gap: var(--s-6);
            padding: 40px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-lg);
            background: var(--glass-bg);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
        }
        .detail-row:nth-child(even) { flex-direction: row-reverse; }
        .detail-visual {
            flex: 0 0 200px;
            height: 140px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: var(--r-lg);
            background: linear-gradient(135deg, rgba(157, 253, 0, .14), rgba(10, 132, 255, .12));
            color: var(--brand-amber);
            font-size: 64px;
        }
        .detail-text { flex: 1; }
        .detail-text h3 { font-size: 22px; margin-bottom: 10px; }
        .detail-text p { color: var(--text-secondary); font-size: 15px; line-height: 1.75; margin: 0; }

        /* ===== 图书管理规则公告栏 ===== */
        .notice-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: var(--s-5);
        }
        .notice-card {
            display: flex;
            gap: 18px;
            padding: 18px;
            border: 1px solid var(--glass-border);
            border-radius: var(--r-lg);
            background: var(--glass-bg);
            -webkit-backdrop-filter: var(--glass-blur);
            backdrop-filter: var(--glass-blur);
            text-decoration: none;
            color: inherit;
            transition: transform var(--dur) var(--ease), border-color var(--dur) var(--ease), box-shadow var(--dur) var(--ease);
        }
        .notice-card:hover {
            transform: translateY(-4px);
            border-color: rgba(157, 253, 0, .3);
            box-shadow: 0 12px 32px rgba(0, 0, 0, .45);
            text-decoration: none;
        }
        .notice-thumb {
            flex: 0 0 92px;
            height: 70px;
            border-radius: var(--r-md);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #fff;
        }
        .notice-thumb svg { width: 30px; height: 30px; }
        .thumb-0 { background: linear-gradient(135deg, #7ecb00, #0A84FF); }
        .thumb-1 { background: linear-gradient(135deg, #0A84FF, #BF5AF2); }
        .thumb-2 { background: linear-gradient(135deg, #FF9F0A, #FF375F); }
        .thumb-3 { background: linear-gradient(135deg, #FF375F, #BF5AF2); }
        .thumb-4 { background: linear-gradient(135deg, #BF5AF2, #0A84FF); }
        .thumb-5 { background: linear-gradient(135deg, #64D2FF, #7ecb00); }

        .notice-info { flex: 1; min-width: 0; }
        .notice-info h3 {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-pure);
            margin: 0 0 6px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .notice-summary {
            font-size: 13px;
            color: var(--text-secondary);
            line-height: 1.6;
            margin: 0 0 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        .notice-time {
            display: flex;
            align-items: center;
            gap: 5px;
            font-size: 12px;
            color: var(--text-3);
        }
        .notice-time svg { width: 13px; height: 13px; }

        /* 底部 CTA */
        .cta-band {
            text-align: center;
            padding: 72px 24px;
            margin-top: 40px;
            border: 1px solid rgba(157, 253, 0, .25);
            border-radius: var(--r-lg);
            background:
                radial-gradient(600px 300px at 50% 0%, rgba(157, 253, 0, .14), transparent 70%),
                var(--glass-bg);
        }
        .cta-band h2 { font-size: clamp(24px, 4vw, 36px); }
        .cta-band p { color: var(--text-secondary); margin: 14px 0 32px; }
        .cta-band .cta { display: flex; gap: var(--s-3); justify-content: center; flex-wrap: wrap; }

        footer {
            max-width: 1080px;
            margin: 0 auto;
            padding: 40px 24px;
            text-align: center;
            color: var(--text-3);
            font-size: 13px;
        }

        @media (max-width: 720px) {
            .hero { padding: 80px 20px 60px; }
            .detail-row, .detail-row:nth-child(even) { flex-direction: column; text-align: center; }
            .detail-visual { flex: none; width: 100%; }
            .landing-nav .links a.nav-hide { display: none; }
        }

        /* ===== 亮色主题覆盖（落地页） ===== */
        html[data-theme="light"] .landing {
            background:
                radial-gradient(1000px 600px at 50% -10%, rgba(232, 71, 26, .10), transparent 60%),
                radial-gradient(800px 500px at 90% 10%, rgba(255, 159, 10, .08), transparent 55%),
                var(--deep-space);
        }
        html[data-theme="light"] .landing::before {
            background-image:
                linear-gradient(rgba(24, 26, 32, .05) 1px, transparent 1px),
                linear-gradient(90deg, rgba(24, 26, 32, .05) 1px, transparent 1px);
        }
        html[data-theme="light"] .landing-nav { background: rgba(255, 255, 255, .75); }
        html[data-theme="light"] .landing-nav .brand .logo { color: #fff; }
        html[data-theme="light"] .landing-nav .links a:hover { background: rgba(24, 26, 32, .05); }
        html[data-theme="light"] .hero .badge {
            border-color: rgba(232, 71, 26, .30);
            background: rgba(232, 71, 26, .08);
        }
        html[data-theme="light"] .spotlight .spot-base { color: #E8471A; }
        html[data-theme="light"] .spotlight .spot-glare {
            color: #fff;
            background: radial-gradient(
                circle var(--spot-r) at var(--spot-x) var(--spot-y),
                rgba(150, 42, 8, .96) 0%,
                rgba(150, 42, 8, .92) 68%,
                rgba(150, 42, 8, 0) 100%
            );
        }
        html[data-theme="light"] .feature-card:hover,
        html[data-theme="light"] .notice-card:hover {
            border-color: rgba(232, 71, 26, .28);
            box-shadow: 0 12px 32px rgba(20, 22, 28, .10);
        }
        html[data-theme="light"] .detail-visual {
            background: linear-gradient(135deg, rgba(232, 71, 26, .14), rgba(255, 159, 10, .12));
        }
        html[data-theme="light"] .cta-band {
            border-color: rgba(232, 71, 26, .22);
            background:
                radial-gradient(600px 300px at 50% 0%, rgba(232, 71, 26, .10), transparent 70%),
                var(--glass-bg);
        }
    </style>
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.5"></script>
</head>
<body class="landing">
    <nav class="landing-nav">
        <a class="brand" href="${ctx}/">
            <span class="logo">书</span>
            <span>智慧图书馆</span>
        </a>
        <div class="links">
            <a class="nav-hide" href="#features">特性</a>
            <a class="nav-hide" href="#about">关于</a>
            <a class="nav-hide" href="#notice">公告</a>
            <button class="btn btn-plain btn-sm theme-toggle" type="button" data-theme-toggle aria-pressed="false" title="切换到亮色模式">
                <svg class="ico-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
                <svg class="ico-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></svg>
            </button>
            <a class="btn btn-plain btn-sm gh-link" href="https://github.com/Gliertudou/SLMS" target="_blank" rel="noopener noreferrer" title="GitHub 仓库">
                <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 .5C5.73.5.5 5.74.5 12.02c0 5.03 3.26 9.29 7.78 10.79.57.1.78-.25.78-.55 0-.27-.01-1.16-.02-2.1-3.17.69-3.84-1.34-3.84-1.34-.52-1.32-1.27-1.67-1.27-1.67-1.04-.71.08-.7.08-.7 1.15.08 1.76 1.18 1.76 1.18 1.02 1.75 2.68 1.25 3.33.95.1-.74.4-1.25.72-1.54-2.53-.29-5.2-1.27-5.2-5.64 0-1.25.45-2.27 1.18-3.07-.12-.29-.51-1.45.11-3.02 0 0 .96-.31 3.14 1.17a10.9 10.9 0 0 1 2.86-.39c.97 0 1.95.13 2.86.39 2.18-1.48 3.14-1.17 3.14-1.17.62 1.57.23 2.73.11 3.02.74.8 1.18 1.82 1.18 3.07 0 4.38-2.67 5.35-5.21 5.63.41.36.78 1.06.78 2.14 0 1.55-.01 2.8-.01 3.18 0 .31.21.66.79.55A11.51 11.51 0 0 0 23.5 12.02C23.5 5.74 18.27.5 12 .5z"/></svg>
                GitHub
            </a>
            <a class="btn btn-plain btn-sm" href="${ctx}/admin/login">管理员入口</a>
            <a class="btn btn-primary btn-sm" href="${ctx}/login">读者登录</a>
        </div>
    </nav>

    <section class="hero">
        <span class="badge">● 数字化图书馆借阅管理平台</span>
        <h1 class="spotlight" aria-label="Library as Service">
            <span class="spot-layer spot-base" aria-hidden="true">Library as Service</span>
            <span class="spot-layer spot-glare" aria-hidden="true">Library as Service</span>
        </h1>
        <div class="zh">图书馆即服务</div>
        <p class="sub">
            一站式数字化图书馆借阅管理，让借还、预约、信用与统计更简单高效。
            极简、现代、为阅读而生。
        </p>
        <div class="cta">
            <a class="btn btn-primary" href="${ctx}/login">立即开始 →</a>
            <a class="btn btn-plain" href="#features">了解更多</a>
        </div>
    </section>

    <section class="wrap section" id="features">
        <h2 class="section-title">核心能力</h2>
        <p class="section-desc">从借阅到信用，覆盖图书馆运营的每一个环节</p>
        <div class="feature-grid">
            <div class="feature-card">
                <span class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
                <h3>智能借阅</h3>
                <p>借书、还书、续借全流程自助，借阅额度与信用档位实时校验，逾期自动生成阶梯罚金。</p>
            </div>
            <div class="feature-card">
                <span class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
                <h3>预约排队</h3>
                <p>缺书可预约排队，复本回库自动通知队首读者，取书不跑空、资源不闲置。</p>
            </div>
            <div class="feature-card">
                <span class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="7"/><polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88"/></svg></span>
                <h3>信用体系</h3>
                <p>信用分分档管理借阅额度，罚金缴纳与信用流水全程可追溯，公平透明。</p>
            </div>
        </div>
    </section>

    <section class="wrap section" id="about">
        <h2 class="section-title">为阅读而生</h2>
        <p class="section-desc">每一个细节，都围绕高效与体验打磨</p>
        <div class="detail-list">
            <div class="detail-row">
                <div class="detail-visual">🔍</div>
                <div class="detail-text">
                    <h3>图书检索与详情</h3>
                    <p>海量馆藏一键检索，渐变封面 + 星级评分 + 读者评论区，选书不再盲目。</p>
                </div>
            </div>
            <div class="detail-row">
                <div class="detail-visual">🔄</div>
                <div class="detail-text">
                    <h3>借还柜台</h3>
                    <p>管理员代借代还一站式操作，柜台效率翻倍，服务体验更顺畅。</p>
                </div>
            </div>
            <div class="detail-row">
                <div class="detail-visual">📊</div>
                <div class="detail-text">
                    <h3>数据洞察</h3>
                    <p>借阅排行、逾期清单、按日借还量可视化，运营决策有据可依。</p>
                </div>
            </div>
            <div class="detail-row">
                <div class="detail-visual">🛡️</div>
                <div class="detail-text">
                    <h3>权限分级</h3>
                    <p>读者 / 管理员双端分离，后台写操作全程留痕，安全可控。</p>
                </div>
            </div>
        </div>
    </section>

    <section class="wrap section" id="notice">
        <h2 class="section-title">图书管理规则公告</h2>
        <p class="section-desc">入馆须知、借阅规则、违章处理与赔偿办法，一次看全</p>
        <div class="notice-grid">
            <c:forEach var="n" items="${noticeList}" varStatus="st">
                <a class="notice-card" href="${ctx}/notice?id=${n.noticeId}">
                    <span class="notice-thumb thumb-${st.index % 6}">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
                    </span>
                    <span class="notice-info">
                        <h3>${fn:escapeXml(n.title)}</h3>
                        <p class="notice-summary">${fn:escapeXml(n.summary)}</p>
                        <span class="notice-time">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                            <fmt:formatDate value="${n.publishTime}" pattern="yyyy-MM-dd HH:mm"/>
                        </span>
                    </span>
                </a>
            </c:forEach>
        </div>
    </section>

    <section class="wrap">
        <div class="cta-band">
            <h2>准备好开始了吗？</h2>
            <p>立即体验数字化图书馆借阅管理</p>
            <div class="cta">
                <a class="btn btn-primary" href="${ctx}/login">读者登录</a>
                <a class="btn btn-plain" href="${ctx}/admin/login">管理员入口</a>
            </div>
        </div>
    </section>

    <footer>© 2026 广州理工学院图书馆借阅管理系统 · Library as Service</footer>

    <script>
        /* ===== 锚点平滑滚动：拦截 #hash 链接，改用 scrollIntoView 平滑定位 ===== */
        (function () {
            var reduced = window.matchMedia
                && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
            if (reduced) return; // 用户偏好减少动效时，回退为浏览器默认跳转

            var OFFSET = 96; // sticky 导航栏高度补偿

            document.addEventListener('click', function (e) {
                var link = e.target;
                // 向上查找最近的 a[href^="#"]，兼容文本节点
                while (link && link !== document && !(link.getAttribute && link.getAttribute('href') && link.getAttribute('href').charAt(0) === '#')) {
                    link = link.parentNode;
                }
                if (!link || link === document) return;

                var id = link.getAttribute('href').slice(1);
                if (!id) return;
                var target = document.getElementById(id);
                if (!target) return;

                e.preventDefault();

                // 记录目标位置并滚动（兼容不支持 scrollTo 选项的旧浏览器）
                var top = target.getBoundingClientRect().top + window.pageYOffset - OFFSET;
                if (window.scrollTo && typeof window.scrollTo === 'function') {
                    try {
                        window.scrollTo({ top: top, behavior: 'smooth' });
                    } catch (err) {
                        window.scrollTo(0, top);
                    }
                }
            });
        })();

        /* ===== Hero 文字探照灯：圆形蒙版 + 深色圆背景跟随鼠标 ===== */
        (function () {
            var spot = document.querySelector('.spotlight');
            if (!spot) return;

            var RADIUS_RATIO = 0.62;   // 光圈半径 = 文字高度 × 该比例
            var EASE = 0.14;           // 缓动系数（越小越平滑）

            var x = 0, y = 0, r = 0;        // 当前值（px）
            var tx = 0, ty = 0, tr = 0;     // 目标值（px）
            var rafId = null;
            var active = false;

            // 把当前值写入 CSS 变量，驱动 clip-path 与圆形背景
            function apply() {
                spot.style.setProperty('--spot-x', x + 'px');
                spot.style.setProperty('--spot-y', y + 'px');
                spot.style.setProperty('--spot-r', r + 'px');
            }

            // 逐帧缓动逼近目标
            function loop() {
                rafId = null;
                x += (tx - x) * EASE;
                y += (ty - y) * EASE;
                r += (tr - r) * EASE;
                apply();

                var moving = Math.abs(tx - x) > 0.1
                        || Math.abs(ty - y) > 0.1
                        || Math.abs(tr - r) > 0.1;
                if (active || moving) {
                    rafId = requestAnimationFrame(loop);
                }
            }

            function start() {
                if (rafId === null) rafId = requestAnimationFrame(loop);
            }

            // 鼠标在文字区域内移动：更新圆心与半径
            spot.addEventListener('pointermove', function (e) {
                var rect = spot.getBoundingClientRect();
                tx = e.clientX - rect.left;
                ty = e.clientY - rect.top;
                tr = Math.max(rect.height * RADIUS_RATIO, 48);

                if (!active) {
                    // 首次进入时直接定位，避免光圈从左上角飞入
                    if (x === 0 && y === 0) { x = tx; y = ty; }
                    active = true;
                }
                start();
            });

            // 鼠标离开文字区域：光圈收起
            spot.addEventListener('pointerleave', function () {
                active = false;
                tr = 0;
                start();
            });
        })();
    </script>
</body>
</html>
