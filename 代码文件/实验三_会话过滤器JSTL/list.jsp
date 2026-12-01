<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="page" value="playlist"/>
<c:set var="title" value="全部歌单"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<main class="wrap">
    <div class="page-head">
        <div>
            <div class="eyebrow">Playlists</div>
            <h1>全部歌单</h1>
            <p>共 ${empty playlistList ? 0 : fn:length(playlistList)} 张歌单</p>
        </div>

        <form class="search" action="${pageContext.request.contextPath}/playlist" method="get">
            <input type="hidden" name="action" value="list">
            <input type="text" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="搜索歌单标题 / 简介">
            <button type="submit" class="btn btn-ghost btn-sm">搜索</button>
            <c:if test="${not empty keyword}">
                <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn btn-ghost btn-sm">清除</a>
            </c:if>
        </form>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-error"><span>!</span><span>${fn:escapeXml(error)}</span></div>
    </c:if>
    <c:if test="${not empty keyword}">
        <div class="alert alert-info">
            <span>⌕</span><span>关键词「${fn:escapeXml(keyword)}」的搜索结果</span>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty playlistList}">
            <div class="empty">
                <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="#9aa89a" stroke-width="1.3">
                    <circle cx="12" cy="12" r="9"/>
                    <path d="M9 15V9.5l6-1.5V14"/>
                    <circle cx="7.6" cy="15" r="1.6"/>
                    <circle cx="13.6" cy="14" r="1.6"/>
                </svg>
                <p>${empty keyword ? '暂时还没有歌单' : '没有找到匹配的歌单'}</p>
                <a href="${pageContext.request.contextPath}/playlist?action=add" class="btn">新建歌单</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid">
                <c:forEach var="p" items="${playlistList}">
                    <a class="card" href="${pageContext.request.contextPath}/playlist?action=detail&id=${p.id}">
                        <div class="card-cover">
                            <c:set var="coverKey" value="${p.cover}"/>
                            <%@ include file="/WEB-INF/inc/cover.jsp" %>
                        </div>
                        <div class="card-body">
                            <div class="card-title">${fn:escapeXml(p.title)}</div>
                            <div class="card-desc">${fn:escapeXml(p.description)}</div>
                            <div class="card-foot">
                                <span class="tag" style="color:${p.tagColor};">${fn:escapeXml(p.tagName)}</span>
                                <span>♡ ${p.collectCount}</span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<footer class="footer">
    <span>自然之音 · JavaEE 课程设计</span>
    <span>JDK 21 / Tomcat 11 / MySQL 9</span>
</footer>
</body>
</html>
