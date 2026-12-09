<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人主页 - 图书馆借阅管理系统</title>
    <link rel="stylesheet" href="${ctx}/css/app.css?v=3.5">
    <script src="${pageContext.request.contextPath}/js/theme.js?v=3.5"></script>
</head>
<body>
<%@ include file="/common/reader-nav.jsp" %>
    <div class="page-head">
        <h1>个人主页</h1>
        <p class="sub">查看并修改你的个人资料与密码</p>
    </div>

    <c:if test="${not empty msg}">
        <div class="alert ${msgOk ? 'alert-ok' : 'alert-err'}" role="alert">${fn:escapeXml(msg)}</div>
    </c:if>

    <%-- 个人资料 --%>
    <div class="card">
        <div class="card-header"><h2>个人资料</h2></div>
        <form method="post" action="${ctx}/reader/profile" class="profile-form form-grid">
            <input type="hidden" name="action" value="profile"/>
            <div class="field">
                <label>借阅卡号</label>
                <input class="input" type="text" value="${fn:escapeXml(profile.cardNo)}" disabled/>
            </div>
            <div class="field">
                <label>手机号</label>
                <input class="input" type="text" value="${fn:escapeXml(profile.phone)}" disabled/>
                <p class="hint">卡号与手机号不可自行修改，如有需要请联系管理员</p>
            </div>
            <div class="field">
                <label for="name">姓名 <span class="req">*</span></label>
                <input class="input" id="name" name="name" type="text" maxlength="50"
                       value="${fn:escapeXml(profile.name)}" required/>
            </div>
            <div class="field">
                <label for="email">邮箱</label>
                <input class="input" id="email" name="email" type="email" maxlength="100"
                       value="${fn:escapeXml(profile.email)}" placeholder="example@mail.com"/>
            </div>
            <div class="field">
                <label for="college">学院 / 专业</label>
                <select class="input" id="college" name="college">
                    <option value="">未选择</option>
                    <option value="计算机学院" ${profile.college eq '计算机学院' ? 'selected' : ''}>计算机学院</option>
                    <option value="电子信息学院" ${profile.college eq '电子信息学院' ? 'selected' : ''}>电子信息学院</option>
                    <option value="机械工程学院" ${profile.college eq '机械工程学院' ? 'selected' : ''}>机械工程学院</option>
                    <option value="外国语学院" ${profile.college eq '外国语学院' ? 'selected' : ''}>外国语学院</option>
                    <option value="经济管理学院" ${profile.college eq '经济管理学院' ? 'selected' : ''}>经济管理学院</option>
                    <option value="艺术设计学院" ${profile.college eq '艺术设计学院' ? 'selected' : ''}>艺术设计学院</option>
                </select>
            </div>
            <div class="actions">
                <button type="submit" class="btn btn-primary">保存资料</button>
            </div>
        </form>
    </div>

    <%-- 修改密码 --%>
    <div class="card">
        <div class="card-header"><h2>修改密码</h2></div>
        <form method="post" action="${ctx}/reader/profile" class="profile-form form-grid">
            <input type="hidden" name="action" value="password"/>
            <div class="field">
                <label for="oldPassword">原密码 <span class="req">*</span></label>
                <input class="input" id="oldPassword" name="oldPassword" type="password" required/>
            </div>
            <div class="field">
                <label for="newPassword">新密码 <span class="req">*</span></label>
                <input class="input" id="newPassword" name="newPassword" type="password"
                       minlength="6" maxlength="16" required/>
                <p class="hint">6-16 位，且同时包含字母和数字</p>
            </div>
            <div class="field">
                <label for="confirmPassword">确认新密码 <span class="req">*</span></label>
                <input class="input" id="confirmPassword" name="confirmPassword" type="password"
                       minlength="6" maxlength="16" required/>
            </div>
            <div class="actions">
                <button type="submit" class="btn btn-primary">修改密码</button>
            </div>
        </form>
    </div>
</main>
</div>
</body>
</html>
