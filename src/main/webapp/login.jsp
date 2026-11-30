<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:if test="${not empty sessionScope.loginUser}">
    <c:redirect url="/index.jsp"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>登录 · 自然之音</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="auth-page">
    <div class="auth-card">
        <div class="auth-head">
            <svg width="40" height="40" viewBox="0 0 24 24" fill="none">
                <path d="M4 17c2.2 0 2.2-2.4 4.4-2.4S10.6 17 12.8 17s2.2-2.4 4.4-2.4S19.4 17 21 17"
                      stroke="#5b8c5a" stroke-width="1.6" stroke-linecap="round"/>
                <path d="M4 12c2.2 0 2.2-2.4 4.4-2.4S10.6 12 12.8 12s2.2-2.4 4.4-2.4S19.4 12 21 12"
                      stroke="#8fa982" stroke-width="1.4" stroke-linecap="round" opacity=".7"/>
                <circle cx="12" cy="5.5" r="2.2" stroke="#3f6b45" stroke-width="1.6"/>
            </svg>
            <h1>欢迎回来</h1>
            <p>登录后即可收藏喜欢的自然歌单</p>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><span>!</span><span>${fn:escapeXml(error)}</span></div>
        </c:if>
        <c:if test="${not empty success}">
            <div class="alert alert-success"><span>✓</span><span>${fn:escapeXml(success)}</span></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
            <div class="field">
                <label for="username">用户名</label>
                <input type="text" id="username" name="username"
                       value="${fn:escapeXml(username)}" placeholder="请输入用户名" required>
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input type="password" id="password" name="password" placeholder="请输入密码" required>
            </div>
            <button type="submit" class="btn btn-block">登录</button>
        </form>

        <div class="auth-foot">
            还没有账号？<a href="${pageContext.request.contextPath}/register.jsp">立即注册</a>
        </div>
        <div class="auth-foot" style="margin-top:8px;font-size:12px;color:#a9b2a9;">
            演示账号 admin / 123456
        </div>
    </div>
</div>
</body>
</html>
