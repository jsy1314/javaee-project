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
    <title>注册 · 自然之音</title>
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
            <h1>创建账号</h1>
            <p>注册后可以创建歌单、收藏自然声音</p>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><span>!</span><span>${fn:escapeXml(error)}</span></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post" autocomplete="off">
            <div class="field">
                <label for="username">用户名</label>
                <input type="text" id="username" name="username"
                       value="${fn:escapeXml(username)}" placeholder="2 ~ 30 个字符" required>
            </div>
            <div class="field">
                <label for="nickname">昵称（选填）</label>
                <input type="text" id="nickname" name="nickname"
                       value="${fn:escapeXml(nickname)}" placeholder="不填则与用户名相同">
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input type="password" id="password" name="password" placeholder="至少 6 位" required>
            </div>
            <div class="field">
                <label for="confirm">确认密码</label>
                <input type="password" id="confirm" name="confirm" placeholder="再输入一次" required>
                <div class="hint" id="tip"></div>
            </div>
            <button type="submit" class="btn btn-block">注册</button>
        </form>

        <div class="auth-foot">
            已有账号？<a href="${pageContext.request.contextPath}/login.jsp">去登录</a>
        </div>
    </div>
</div>

<script>
    // 前端即时校验两次密码是否一致，减少一次往返
    (function () {
        var pwd = document.getElementById('password');
        var confirm = document.getElementById('confirm');
        var tip = document.getElementById('tip');
        function check() {
            if (!confirm.value) { tip.textContent = ''; return; }
            if (pwd.value === confirm.value) {
                tip.textContent = '两次输入一致';
                tip.style.color = '#3f6b45';
            } else {
                tip.textContent = '两次输入的密码不一致';
                tip.style.color = '#a8553f';
            }
        }
        pwd.addEventListener('input', check);
        confirm.addEventListener('input', check);
    })();
</script>
</body>
</html>
