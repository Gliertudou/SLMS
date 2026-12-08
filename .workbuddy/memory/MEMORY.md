# SLMS 项目约定

## 样式缓存版本号约定（强制）
- 全站 CSS 统一引用 `app.css?v=N`（当前 `v=26`）。
- `theme.js` 引用带版本号 `js/theme.js?v=N`（当前 `v=2`），改 theme.js 逻辑后需同步递增。
- **每次修改 `web/css/app.css` 样式后，必须递增一次版本号**（`v=19 → v=20` → …），同步更新所有引用该样式的 JSP 的 `<link>` 标签，以强制刷新浏览器缓存。
- 版本号批量替换命令（在项目根目录执行）：
  ```bash
  for f in $(grep -rl 'app\.css?v=<旧>' web --include='*.jsp'); do sed -i 's/app\.css?v=<旧>/app.css?v=<新>/g' "$f"; done
  ```
- 注意：不要用 `xargs sed -i`（Git Bash 下可能报 `environment is too large` 导致替换静默失败），用 for 循环逐个文件替换更可靠，替换后必须用 `grep -r ... | wc -l` 核对新旧命中数。

## 架构红线（不可触碰）
- 前端为 JSP + JSTL + 原生 CSS/JS，Servlet 负责路由与数据；无构建工具、无前端框架。
- 美化改动仅限 `web/css/app.css`、`web/js/theme.js` 及 JSP 中纯展示性 class/包裹层/无障碍属性。
- 禁止改动：`src/`、`web/WEB-INF/web.xml`、Servlet 映射、EL/JSTL 数据绑定、表单 `action/method/name`、`theme.js` 的主题切换与 localStorage 逻辑、DAO/Service/Controller。

## 确认交互约定（强制）
- 所有「确认操作」统一使用**居中自定义确认浮窗**，禁止使用浏览器原生 `confirm()` / `alert()` 通知浮窗。
- 实现：`web/js/confirm.js` 全局提供居中确认浮窗；表单加 `data-confirm="文案"` 属性（不加 `onsubmit`），提交时自动拦截并弹浮窗，点「确定」后 `form.submit()` 继续提交。
- 样式：`.confirm-card` / `.confirm-msg` / `.confirm-actions` 复用 `.modal-mask`/`.modal-card` 体系。
- 新增确认操作时，按此模式添加 `data-confirm` 并在页面 `<head>` 引入 `confirm.js`。
