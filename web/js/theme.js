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
            btns[i].setAttribute('title', light ? '切换到暗色模式' : '切换到亮色模式');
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

        // 首屏内容立即呈现，避免入场动画造成闪烁；仅观察初始视口之外的元素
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
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', setupReveal);
    } else {
        setupReveal();
    }
})();
