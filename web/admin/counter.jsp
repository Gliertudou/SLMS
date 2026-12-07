<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>借还柜台 - 广州理工学院图书馆借阅管理系统</title>
</head>
<body>
<h2>借还柜台</h2>
<p style="color:red;">${msg}</p>

<h3>柜台代借（凭卡号）</h3>
<form action="${ctx}/admin/counter" method="post">
    <input type="hidden" name="action" value="borrow">
    读者卡号：<input type="text" name="cardNo" required>
    图书ISBN：<input type="text" name="isbn" required>
    <button type="submit">借出</button>
</form>

<h3>柜台代还（凭ISBN）</h3>
<form action="${ctx}/admin/counter" method="get">
    图书ISBN：<input type="text" name="isbn" value="${returnIsbn}" required>
    <button type="submit">查询在借记录</button>
</form>

<c:if test="${returnList != null}">
    <p>「${returnIsbn}」的在借记录（${returnList.size()} 条）：</p>
    <c:if test="${empty returnList}">
        <p>暂无在借记录。</p>
    </c:if>
    <c:if test="${not empty returnList}">
        <table border="1" cellpadding="5">
            <tr>
                <th>书名</th><th>读者</th><th>借出时间</th><th>应还时间</th><th>状态</th><th>操作</th>
            </tr>
            <c:forEach items="${returnList}" var="br">
            <tr>
                <td>${br.bookTitle}</td>
                <td>${br.readerName}</td>
                <td><fmt:formatDate value="${br.borrowDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td><fmt:formatDate value="${br.dueDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                <td>${br.status == 3 ? '逾期未还' : '借出'}</td>
                <td>
                    <form method="post" action="${ctx}/admin/counter" style="display:inline;"
                          onsubmit="return confirm('确认归还该书？');">
                        <input type="hidden" name="action" value="return">
                        <input type="hidden" name="borrowId" value="${br.borrowId}">
                        <input type="hidden" name="returnIsbn" value="${returnIsbn}">
                        <button type="submit">还书</button>
                    </form>
                    <form method="post" action="${ctx}/admin/counter" style="display:inline;"
                          onsubmit="return confirm('确认登记遗失并生成赔偿罚金？将核减该复本库存。');">
                        <input type="hidden" name="action" value="reportLoss">
                        <input type="hidden" name="borrowId" value="${br.borrowId}">
                        <input type="hidden" name="returnIsbn" value="${returnIsbn}">
                        赔偿金额：<input type="number" name="amount" min="0.01" step="0.01" required style="width:70px;">
                        <button type="submit">遗失赔偿</button>
                    </form>
                </td>
            </tr>
            </c:forEach>
        </table>
    </c:if>
</c:if>

<p><a href="${ctx}/admin/index.jsp">返回后台首页</a></p>
</body>
</html>
