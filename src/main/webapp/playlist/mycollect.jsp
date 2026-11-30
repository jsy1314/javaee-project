<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="page" value="collect"/>
<c:set var="title" value="我的收藏"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<main class="wrap">
    <div class="page-head">
        <div>
            <div class="eyebrow">My Collection</div>
            <h1>我的收藏</h1>
            <p>
                <c:choose>
                    <c:when test="${not empty sessionScope.loginUser}">
                        ${sessionScope.loginUser.nickname} 收藏了
                        ${empty collectList ? 0 : fn:length(collectList)} 张歌单
                    </c:when>
                    <c:otherwise>登录后可查看收藏</c:otherwise>
                </c:choose>
            </p>
        </div>
        <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn btn-ghost btn-sm">去发现更多</a>
    </div>

    <c:choose>
        <c:when test="${empty sessionScope.loginUser}">
            <div class="empty">
                <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="#9aa89a" stroke-width="1.3">
                    <path d="M12 20s-7-4.3-7-9.2A4.1 4.1 0 0 1 12 8a4.1 4.1 0 0 1 7 2.8C19 15.7 12 20 12 20z"/>
                </svg>
                <p>登录后才能查看自己的收藏</p>
                <a href="${pageContext.request.contextPath}/login.jsp" class="btn">去登录</a>
            </div>
        </c:when>
        <c:when test="${empty collectList}">
            <div class="empty">
                <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="#9aa89a" stroke-width="1.3">
                    <path d="M12 20s-7-4.3-7-9.2A4.1 4.1 0 0 1 12 8a4.1 4.1 0 0 1 7 2.8C19 15.7 12 20 12 20z"/>
                </svg>
                <p>还没有收藏任何歌单，去挑一张喜欢的吧</p>
                <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn">浏览歌单</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="grid">
                <c:forEach var="p" items="${collectList}">
                    <div class="card" style="cursor:default;">
                        <a class="card-cover" style="display:block;"
                           href="${pageContext.request.contextPath}/playlist?action=detail&id=${p.id}">
                            <c:set var="coverKey" value="${p.cover}"/>
                            <%@ include file="/WEB-INF/inc/cover.jsp" %>
                        </a>
                        <div class="card-body">
                            <a class="card-title"
                               href="${pageContext.request.contextPath}/playlist?action=detail&id=${p.id}">
                                ${fn:escapeXml(p.title)}
                            </a>
                            <div class="card-desc">${fn:escapeXml(p.description)}</div>
                            <div class="card-foot">
                                <span class="tag" style="color:${p.tagColor};">${fn:escapeXml(p.tagName)}</span>
                                <a href="${pageContext.request.contextPath}/collect?action=toggle&id=${p.id}&from=my"
                                   style="font-size:12px;color:#a8553f;">取消收藏</a>
                            </div>
                        </div>
                    </div>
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
