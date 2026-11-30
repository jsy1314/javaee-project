<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
    公共 <head> 与顶部导航
    使用方式：
        <c:set var="page" value="home"/>
        <c:set var="title" value="首页"/>
        <%@ include file="/WEB-INF/inc/header.jsp" %>
--%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${empty title ? '自然音乐' : title} · 自然之音</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <c:if test="${bodyClass eq 'play-page'}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/player-page.css?v=<%= System.currentTimeMillis() %>">
    </c:if>
</head>
<body class="${empty bodyClass ? '' : bodyClass}">

<nav class="nav">
    <div class="nav-inner">
        <a class="brand" href="${pageContext.request.contextPath}/index.jsp">
            <svg width="26" height="26" viewBox="0 0 24 24" fill="none">
                <path d="M4 17c2.2 0 2.2-2.4 4.4-2.4S10.6 17 12.8 17s2.2-2.4 4.4-2.4S19.4 17 21 17"
                      stroke="#5b8c5a" stroke-width="1.6" stroke-linecap="round"/>
                <path d="M4 12c2.2 0 2.2-2.4 4.4-2.4S10.6 12 12.8 12s2.2-2.4 4.4-2.4S19.4 12 21 12"
                      stroke="#8fa982" stroke-width="1.4" stroke-linecap="round" opacity=".7"/>
                <circle cx="12" cy="5.5" r="2.2" stroke="#3f6b45" stroke-width="1.6"/>
            </svg>
            <span>自然之音<small>NATURESOUND</small></span>
        </a>

        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/index.jsp"
               class="${page eq 'home' ? 'active' : ''}">首页</a>
            <a href="${pageContext.request.contextPath}/playlist?action=list"
               class="${page eq 'playlist' ? 'active' : ''}">全部歌单</a>
            <a href="${pageContext.request.contextPath}/tag?action=list"
               class="${page eq 'tag' ? 'active' : ''}">标签</a>
            <a href="${pageContext.request.contextPath}/collect?action=my"
               class="${page eq 'collect' ? 'active' : ''}">我的收藏</a>
            <a href="${pageContext.request.contextPath}/playlist?action=add"
               class="${page eq 'add' ? 'active' : ''}">新建歌单</a>
        </div>

        <div class="nav-user">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <span class="avatar">${fn:escapeXml(fn:substring(sessionScope.loginUser.nickname, 0, 1))}</span>
                    <span class="nick">${fn:escapeXml(sessionScope.loginUser.nickname)}</span>
                    <form action="${pageContext.request.contextPath}/logout" method="post" style="display:inline;margin:0;">
                        <input type="hidden" name="csrfToken" value="${csrfToken}">
                        <button type="submit" class="btn btn-ghost btn-sm">退出</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-ghost btn-sm">登录</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-sm">注册</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>

<c:if test="${not empty sessionScope.flash}">
    <%-- flash 提示只显示一次 --%>
    <div class="wrap" style="padding-bottom:0;padding-top:20px;">
        <div class="alert alert-success">
            <span>✓</span><span>${fn:escapeXml(sessionScope.flash)}</span>
        </div>
    </div>
    <c:remove var="flash" scope="session"/>
</c:if>

<c:if test="${not empty sessionScope.flashError}">
    <div class="wrap" style="padding-bottom:0;padding-top:20px;">
        <div class="alert alert-error">
            <span>!</span><span>${fn:escapeXml(sessionScope.flashError)}</span>
        </div>
    </div>
    <c:remove var="flashError" scope="session"/>
</c:if>
