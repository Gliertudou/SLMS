/**
 * Universal centered confirmation dialog.
 * Replaces the browser-native confirm() popup with a centered custom dialog.
 *
 * Usage: add data-confirm="message" to a <form> (no onsubmit needed).
 * On submit the dialog shows; clicking "OK" calls form.submit() to continue.
 * Programmatic submit() does not re-trigger the submit event, so no loop.
 *
 * Presentation-only enhancement: does not change form action/method/fields.
 */
(function () {
    var pendingForm = null;
    var mask = null;
    var msgEl = null;

    // Chinese UI strings as Unicode escapes to avoid any encoding mismatch.
    var T_TITLE = "\u64cd\u4f5c\u786e\u8ba4"; // "Confirm action"
    var T_CLOSE = "\u5173\u95ed";             // "Close"
    var T_CANCEL = "\u53d6\u6d88";            // "Cancel"
    var T_OK = "\u786e\u5b9a";                // "OK"

    function open(message, form) {
        pendingForm = form;
        msgEl.textContent = message;
        mask.hidden = false;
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
        mask = document.createElement('div');
        mask.className = 'modal-mask confirm-mask';
        mask.hidden = true;
        mask.innerHTML =
            '<div class="modal-card confirm-card" role="dialog" aria-modal="true" aria-labelledby="confirm-title">' +
            '  <div class="modal-head">' +
            '    <h3 id="confirm-title">' + T_TITLE + '</h3>' +
            '    <button type="button" class="modal-close" id="confirm-close" aria-label="' + T_CLOSE + '">\u00d7</button>' +
            '  </div>' +
            '  <p class="confirm-msg" id="confirm-msg"></p>' +
            '  <div class="confirm-actions">' +
            '    <button type="button" class="btn btn-plain" id="confirm-cancel">' + T_CANCEL + '</button>' +
            '    <button type="button" class="btn btn-primary" id="confirm-ok">' + T_OK + '</button>' +
            '  </div>' +
            '</div>';
        document.body.appendChild(mask);

        msgEl = document.getElementById('confirm-msg');

        document.getElementById('confirm-ok').addEventListener('click', proceed);
        document.getElementById('confirm-cancel').addEventListener('click', close);
        document.getElementById('confirm-close').addEventListener('click', close);

        mask.addEventListener('click', function (e) {
            if (e.target === mask) {
                close();
            }
        });

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && mask && !mask.hidden) {
                close();
            }
        });
    }

    document.addEventListener('submit', function (e) {
        var form = e.target;
        if (form && form.getAttribute && form.hasAttribute('data-confirm')) {
            e.preventDefault();
            if (!mask) {
                form.submit();
                return;
            }
            open(form.getAttribute('data-confirm'), form);
        }
    }, true);

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();
