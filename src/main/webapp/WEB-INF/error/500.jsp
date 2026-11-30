<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>服务出错了 · 自然之音</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="auth-page">
    <div class="auth-card" style="text-align:center;">
        <div style="font-size:52px;font-weight:700;color:#e0cdc4;line-height:1;">500</div>
        <h1 style="font-size:19px;margin:14px 0 8px;">服务器暂时没能回应</h1>
        <p style="color:var(--muted);font-size:13.5px;margin:0 0 22px;">
            请确认 MySQL 服务已启动、数据库 song_db 已导入，然后重试。
        </p>
        <a href="${pageContext.request.contextPath}/index.jsp" class="btn">回到首页</a>
    </div>
</div>
</body>
</html>
