<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page import="com.demo.dao.PlaylistDao" %>
<%@ page import="com.demo.dao.TagDao" %>
<%@ page import="com.demo.entity.Playlist" %>
<%@ page import="java.util.List" %>
<%
    /* 首页数据准备（学习阶段直接用 JSP 调 DAO，Servlet 版见 PlaylistServlet） */
    PlaylistDao playlistDao = new PlaylistDao();
    List<Playlist> recommendList = playlistDao.findRecommend(4);
    List<Playlist> latestList = playlistDao.findAll();
    if (latestList.size() > 6) {
        latestList = latestList.subList(0, 6);
    }
    pageContext.setAttribute("recommendList", recommendList);
    pageContext.setAttribute("latestList", latestList);
    pageContext.setAttribute("tagList", new TagDao().findAll());
    pageContext.setAttribute("total", playlistDao.countAll());
%>
<c:set var="page" value="home"/>
<c:set var="title" value="首页"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<main class="wrap">

    <%-- 首页横幅 --%>
    <section style="display:grid;grid-template-columns:1.1fr .9fr;gap:34px;align-items:center;margin-bottom:44px;">
        <div>
            <div class="eyebrow">Nature · Sound · Calm</div>
            <h1 style="font-size:34px;line-height:1.32;">
                把山野的声音<br>收进一张歌单
            </h1>
            <p style="color:var(--ink-soft);margin:16px 0 24px;max-width:440px;">
                雨声、溪流、林间鸟鸣——这里收藏的全是自然的声音。
                挑一张喜欢的歌单，戴上耳机，安静十分钟。
            </p>
            <div style="display:flex;gap:12px;flex-wrap:wrap;">
                <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn">浏览全部歌单</a>
                <a href="${pageContext.request.contextPath}/tag?action=list" class="btn btn-ghost">按标签找声音</a>
            </div>
            <p style="margin:22px 0 0;font-size:13px;color:var(--muted);">
                目前收录 <strong style="color:var(--green-deep);">${total}</strong> 张歌单 ·
                <strong style="color:var(--green-deep);">${fn:length(tagList)}</strong> 种自然音标签
            </p>
        </div>
        <div style="border-radius:16px;overflow:hidden;border:1px solid var(--line);height:220px;background:#fff;">
            <svg viewBox="0 0 320 220" preserveAspectRatio="xMidYMid slice" style="width:100%;height:100%;display:block;">
                <rect width="320" height="220" fill="#eef2e7"/>
                <circle cx="248" cy="52" r="26" fill="#f3e6c8"/>
                <path d="M0 150c44-30 78 6 124-14s84-20 196 8v76H0z" fill="#dbe7d6"/>
                <path d="M0 176c56-22 96 6 148-6s92-12 172 10v40H0z" fill="#c6d8bf"/>
                <g fill="#94b189">
                    <path d="M64 176 88 112l24 64z"/>
                    <path d="M118 176 146 96l28 80z"/>
                    <path d="M188 176 208 126l20 50z"/>
                    <path d="M230 176 252 118l22 58z"/>
                </g>
                <g fill="#b5cdab" opacity=".9">
                    <path d="M74 176 88 132l14 44z"/>
                    <path d="M128 176 146 116l18 60z"/>
                    <path d="M240 176 252 134l12 42z"/>
                </g>
                <g stroke="#8fa982" stroke-width="1.8" fill="none" stroke-linecap="round" opacity=".85">
                    <path d="M40 96c10-7 20-7 30 0"/>
                    <path d="M58 110c10-7 20-7 30 0"/>
                </g>
            </svg>
        </div>
    </section>

    <%-- 推荐歌单（占位推荐） --%>
    <section style="margin-bottom:46px;">
        <div class="page-head" style="margin-bottom:18px;">
            <div>
                <h2 style="font-size:20px;">推荐歌单</h2>
                <p>按收藏热度随机挑选的今日推荐
                    <span class="tag tag-plain" style="margin-left:6px;background:#f2efe4;color:#8a7f5c;">推荐算法待接入</span>
                </p>
            </div>
        </div>

        <c:choose>
            <c:when test="${empty recommendList}">
                <div class="empty">
                    <p>还没有歌单，去创建第一张吧</p>
                    <a href="${pageContext.request.contextPath}/playlist?action=add" class="btn">新建歌单</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="grid">
                    <c:forEach var="p" items="${recommendList}">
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
    </section>

    <%-- 最新歌单 --%>
    <section style="margin-bottom:46px;">
        <div class="page-head" style="margin-bottom:18px;">
            <div>
                <h2 style="font-size:20px;">最新收录</h2>
                <p>刚被放进来的自然声音</p>
            </div>
            <a href="${pageContext.request.contextPath}/playlist?action=list" style="font-size:13.5px;">查看全部 →</a>
        </div>
        <div class="grid">
            <c:forEach var="p" items="${latestList}">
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
                            <span>by ${fn:escapeXml(p.creator)}</span>
                        </div>
                    </div>
                </a>
            </c:forEach>
        </div>
    </section>

    <%-- 热门标签 --%>
    <section>
        <div class="page-head" style="margin-bottom:18px;">
            <div>
                <h2 style="font-size:20px;">按自然音色挑选</h2>
                <p>每一种声音，都对应一种心情</p>
            </div>
        </div>
        <div class="tag-wall">
            <c:forEach var="t" items="${tagList}">
                <a class="tag-chip" href="${pageContext.request.contextPath}/tag?action=filter&id=${t.id}">
                    <span class="dot" style="background:${t.color};"></span>
                    <span>${fn:escapeXml(t.name)}</span>
                </a>
            </c:forEach>
        </div>
    </section>
</main>

<footer class="footer">
    <span>自然之音 · JavaEE 课程设计</span>
    <span>JDK 21 / Tomcat 11 / MySQL 9</span>
</footer>
</body>
</html>
