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
})();
