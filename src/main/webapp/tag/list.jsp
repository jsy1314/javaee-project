<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page import="com.demo.dao.TagDao" %>
<%@ page import="com.demo.entity.Tag" %>
<%@ page import="com.demo.dao.PlaylistDao" %>
<c:set var="page" value="tag"/>
<%
    /* 标签墙需要"标签 + 歌单数"，这里在页面里组装一下 */
    TagDao tagDao = new TagDao();
    PlaylistDao playlistDao = new PlaylistDao();
    java.util.List<Tag> all = tagDao.findAll();
    java.util.Map<Integer, Integer> counts = new java.util.HashMap<>();
    for (Tag t : all) {
        counts.put(t.getId(), tagDao.countPlaylists(t.getId()));
    }
    pageContext.setAttribute("tagList", all);
    pageContext.setAttribute("counts", counts);
%>
<c:set var="title" value="${empty tag ? '标签' : '标签筛选'}"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<main class="wrap">

    <c:choose>
        <%-- 单个标签的筛选结果 --%>
        <c:when test="${not empty tag}">
            <div class="page-head">
                <div>
                    <div class="eyebrow">Filter by Tag</div>
                    <h1>${fn:escapeXml(tag.name)}</h1>
                    <p>该标签下有 ${empty playlistList ? 0 : fn:length(playlistList)} 张歌单</p>
                </div>
                <a href="${pageContext.request.contextPath}/tag?action=list" class="btn btn-ghost btn-sm">全部标签</a>
            </div>

            <div class="tag-wall" style="margin-bottom:26px;">
                <c:forEach var="t" items="${tagList}">
                    <a class="tag-chip ${t.id eq tag.id ? 'on' : ''}"
                       href="${pageContext.request.contextPath}/tag?action=filter&id=${t.id}">
                        <span class="dot" style="background:${t.color};"></span>
                        <span>${fn:escapeXml(t.name)}</span>
                        <span class="cnt">${counts[t.id]}</span>
                    </a>
                </c:forEach>
            </div>

            <c:choose>
                <c:when test="${empty playlistList}">
                    <div class="empty">
                        <p>这个标签下还没有歌单</p>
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
        </c:when>

        <%-- 标签墙 --%>
        <c:otherwise>
            <div class="page-head">
                <div>
                    <div class="eyebrow">Tags</div>
                    <h1>自然音标签</h1>
                    <p>按声音的质地挑选歌单，共 ${fn:length(tagList)} 个标签</p>
                </div>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-error"><span>!</span><span>${fn:escapeXml(error)}</span></div>
            </c:if>

            <div class="tag-wall">
                <c:forEach var="t" items="${tagList}">
                    <a class="tag-chip" href="${pageContext.request.contextPath}/tag?action=filter&id=${t.id}">
                        <span class="dot" style="background:${t.color};"></span>
                        <span>${fn:escapeXml(t.name)}</span>
                        <span class="cnt">${counts[t.id]} 张</span>
                    </a>
                </c:forEach>
            </div>

            <div style="margin-top:44px;padding:22px 24px;background:#fff;border:1px solid var(--line);border-radius:14px;color:var(--ink-soft);font-size:13.5px;">
                <strong style="color:var(--ink);">关于标签</strong><br>
                标签由管理员在数据库 <code>t_tag</code> 表中维护，歌单通过 <code>tag_id</code> 关联到唯一主标签。
                如果需要多标签（一张歌单挂在多个声音类别下），可以扩展成 <code>t_playlist_tag</code> 中间表，属于后续扩展点。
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
