/**
 * 通用居中确认浮窗
 * 替换浏览器原生 confirm() 通知浮窗，改为居中的自定义确认对话框。
 *
 * 用法：给 <form> 加 data-confirm="确认文案" 属性（无需 onsubmit），
 * 提交时会先弹出居中浮窗，点击「确定」后以编程方式 form.submit() 继续提交。
 * 编程式 submit 不会再次触发 submit 事件，故不会死循环。
 *
 * 纯展示层增强：不改变表单 action/method/字段，不改变提交语义。
 */
(function () {
    var pendingForm = null;
    var mask = null;
    var msgEl = null;

    function open(message, form) {
        pendingForm = form;
        msgEl.textContent = message;
        mask.hidden = false;
        // 焦点移入浮窗，保证键盘可用性
        document.getElementById('confirm-ok').focus();
    }

    function close() {
        if (mask) {
            mask.hidden = true;
        }
        pendingForm = null;
    }

    function proceed() {
        var form = pendingForm;
        close();
        if (form) {
            form.submit();
        }
    }

    function init() {
        // 惰性创建唯一浮窗（此时 body 已就绪）
        mask = document.createElement('div');
        mask.className = 'modal-mask confirm-mask';
        mask.hidden = true;
        mask.innerHTML =
            '<div class="modal-card confirm-card" role="dialog" aria-modal="true" aria-labelledby="confirm-title">' +
            '  <div class="modal-head">' +
            '    <h3 id="confirm-title">操作确认</h3>' +
            '    <button type="button" class="modal-close" id="confirm-close" aria-label="关闭">\u00d7</button>' +
            '  </div>' +
            '  <p class="confirm-msg" id="confirm-msg"></p>' +
            '  <div class="confirm-actions">' +
            '    <button type="button" class="btn btn-plain" id="confirm-cancel">取消</button>' +
            '    <button type="button" class="btn btn-primary" id="confirm-ok">确定</button>' +
            '  </div>' +
            '</div>';
        document.body.appendChild(mask);

        msgEl = document.getElementById('confirm-msg');

        document.getElementById('confirm-ok').addEventListener('click', proceed);
        document.getElementById('confirm-cancel').addEventListener('click', close);
        document.getElementById('confirm-close').addEventListener('click', close);

        // 点击遮罩空白处关闭
        mask.addEventListener('click', function (e) {
            if (e.target === mask) {
                close();
            }
        });

        // Esc 关闭
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && mask && !mask.hidden) {
                close();
            }
        });
    }

    // 事件委托：拦截所有带 data-confirm 的表单提交（捕获阶段，尽早生效）
    document.addEventListener('submit', function (e) {
        var form = e.target;
        if (form && form.getAttribute && form.hasAttribute('data-confirm')) {
            e.preventDefault();
            if (!mask) {
                // 极端情况下浮窗尚未初始化，则回退为直接提交，保证功能不中断
                form.submit();
                return;
            }
            open(form.getAttribute('data-confirm'), form);
        }
    }, true);

    // 在 DOM 就绪后再创建浮窗，避免 document.body 尚未解析导致报错
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();
