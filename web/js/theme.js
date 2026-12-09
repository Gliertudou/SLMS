/**
 * 亮色 / 暗色主题切换
 * 偏好持久化在 localStorage（key: slms-theme），在 <head> 同步加载以避免首屏闪烁。
 * 页面中任意带 data-theme-toggle 属性的元素都可作为切换按钮。
 */
(function () {
    var KEY = 'slms-theme';
    var root = document.documentElement;

    try {
        var saved = localStorage.getItem(KEY);
        if (saved === 'light') {
            root.setAttribute('data-theme', 'light');
        }
    } catch (e) {
        /* 隐私模式下 localStorage 不可用，忽略 */
    }

    function isLight() {
        return root.getAttribute('data-theme') === 'light';
    }

    function sync() {
        var light = isLight();
        var btns = document.querySelectorAll('[data-theme-toggle]');
        for (var i = 0; i < btns.length; i++) {
            btns[i].setAttribute('aria-pressed', light ? 'true' : 'false');
            btns[i].setAttribute('title', light ? '\u5207\u6362\u5230\u6697\u8272\u6a21\u5f0f' : '\u5207\u6362\u5230\u4eae\u8272\u6a21\u5f0f');
        }
    }

    function toggle() {
        if (isLight()) {
            root.removeAttribute('data-theme');
        } else {
            root.setAttribute('data-theme', 'light');
        }
        try {
            localStorage.setItem(KEY, isLight() ? 'light' : 'dark');
        } catch (e) {
            /* 忽略存储失败 */
        }
        sync();
    }

    document.addEventListener('click', function (e) {
        var target = e.target;
        while (target && target !== document) {
            if (target.getAttribute && target.hasAttribute('data-theme-toggle')) {
                e.preventDefault();
                toggle();
                return;
            }
            target = target.parentNode;
        }
    });

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', sync);
    } else {
        sync();
    }

    /* ======================================================================
       滚动渐出渐入：为页面主内容块在进入视口时施加淡入上移动画。
       纯展示层增强，不读取或改写任何业务数据，不影响路由与表单。
       - 尊重 prefers-reduced-motion，用户偏好减少动效时直接跳过。
       - 不支持 IntersectionObserver 的旧环境自动降级为静态呈现。
       ====================================================================== */
    function setupReveal() {
        // 用户明确要求减少动态时，不做任何滚动动效
        if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            return;
        }
        if (!('IntersectionObserver' in window)) {
            return;
        }

        // 只针对主要内容块，避免逐行文字跳动；列表项数量大时按需限定
        var candidates = document.querySelectorAll(
            '.card, .page-head, .count-item, .quick-card, .review-item, .notice-item'
        );

        // 挂上标记类，CSS 才对这些元素施加“待观察”的隐藏初始态，
        // 确保无 JS / JS 尚未加载时内容照常可见（渐进增强，不依赖脚本）。
        root.classList.add('js-reveal');

        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    entry.target.classList.add('is-revealed');
                    observer.unobserve(entry.target);
                }
            });
        }, {
            threshold: 0.12,
            rootMargin: '0px 0px -8% 0px'
        });

        for (var i = 0; i < candidates.length; i++) {
            observer.observe(candidates[i]);
        }

        // 兜底：若某个元素已位于初始视口内（IntersectionObserver 可能因
        // 时序/rootMargin 未立即回调），主动补标记，避免内容卡在透明态。
        // 同时设置安全超时，确保任何异常情况下内容最终都会完整呈现。
        function forceRevealInView() {
            var vh = window.innerHeight || document.documentElement.clientHeight;
            for (var j = 0; j < candidates.length; j++) {
                var el = candidates[j];
                var rect = el.getBoundingClientRect();
                // 元素顶部已在视口内（含部分露出）即视为可见
                if (rect.top < vh && rect.bottom > 0) {
                    el.classList.add('is-revealed');
                }
            }
        }
        // 延迟到布局稳定后补一次，覆盖首屏内的元素
        setTimeout(forceRevealInView, 60);

        // 终极兜底：滚动监听结束后，任何仍未 reveal 的元素强制显示
        var safetyTimer = setTimeout(function () {
            for (var k = 0; k < candidates.length; k++) {
                candidates[k].classList.add('is-revealed');
            }
        }, 1200);
        // 避免安全兜底与正常滚动 reveal 冲突：一旦用户滚动即取消终极兜底，
        // 交给 IntersectionObserver 正常处理。
        window.addEventListener('scroll', function onScroll() {
            if (safetyTimer) { clearTimeout(safetyTimer); safetyTimer = null; }
            window.removeEventListener('scroll', onScroll);
        }, { passive: true });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', setupReveal);
    } else {
        setupReveal();
    }

    /* ======================================================================
       页面切换过渡（page transition）
       站内整页跳转时，旧页先盖一层渐显蒙版，再执行跳转；新页由 CSS
       的 html.page-enter 规则负责淡入。纯展示层，不拦截表单提交，
       不改变任何链接的 href、目标或路由语义。
       ====================================================================== */
    function setupPageTransition() {
        // 用户明确要求减少动态时，不做蒙版过渡，保持原生跳转
        if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            return;
        }

        // 入场动画标记：让新页面内容淡入
        root.classList.add('page-enter');

        // 注入一个全局蒙版层（惰性创建，不影响既有 DOM 结构）
        var veil = document.createElement('div');
        veil.className = 'page-veil';
        veil.setAttribute('aria-hidden', 'true');
        document.body.appendChild(veil);

        // 判断是否为「站内整页跳转」链接
        function isInternalNav(link) {
            if (!link || link.tagName !== 'A') return false;
            if (link.target && link.target !== '_self') return false;   // 新窗口
            if (link.hasAttribute('download')) return false;             // 下载
            if (link.hasAttribute('data-skip-transition')) return false; // 显式跳过整页过渡（如公告列表切换）
            var href = link.getAttribute('href') || '';
            if (!href) return false;
            if (href.charAt(0) === '#') return false;                    // 锚点
            if (/^(javascript:|mailto:|tel:)/i.test(href)) return false; // 伪协议
            if (/^https?:\/\//i.test(href)) {
                // 绝对外链：仅在指向本站时才过渡
                var origin = location.origin;
                return href.indexOf(origin) === 0;
            }
            return true; // 相对路径 / 绝对路径（站内）
        }

        document.addEventListener('click', function (e) {
            // 组合键（新标签/下载等）交给浏览器默认行为
            if (e.defaultPrevented) return;
            if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
            if (e.button && e.button !== 0) return; // 仅左键

            var link = e.target;
            while (link && link !== document && !(link.tagName === 'A' && link.hasAttribute('href'))) {
                link = link.parentNode;
            }
            if (!link || link === document) return;
            if (!isInternalNav(link)) return;

            // 允许业务脚本（如 confirm.js）先 preventDefault 处理确认流程
            // 若点击已被其它处理器标记处理，则不重复拦截
            e.preventDefault();

            // 显示蒙版，等待其淡入后跳转（快速过渡）
            veil.classList.add('is-on');
            setTimeout(function () {
                // 兜底：若蒙版因某种原因没生效，仍保证跳转
                window.location.href = link.href;
            }, 180);
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', setupPageTransition);
    } else {
        setupPageTransition();
    }
})();
