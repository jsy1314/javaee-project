<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="page" value="playlist"/>
<c:set var="title" value="歌单详情"/>
<c:set var="bodyClass" value="play-page"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<c:choose>
    <c:when test="${empty playlist}">
        <div class="empty">
            <p>歌单不存在或已被删除</p>
            <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn">返回歌单列表</a>
        </div>
    </c:when>
    <c:otherwise>
        <%-- 沉浸式播放页：布局参考主流音乐播放页，声音由浏览器实时合成 --%>
        <div class="studio" id="naturePlayer"
             data-cover="${fn:escapeXml(playlist.cover)}"
             data-tag="${fn:escapeXml(playlist.tagName)}"
             data-title="${fn:escapeXml(playlist.title)}">

            <aside class="sidebar">
                <a class="side-brand" href="${pageContext.request.contextPath}/index.jsp">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none">
                        <path d="M4 17c2.2 0 2.2-2.4 4.4-2.4S10.6 17 12.8 17s2.2-2.4 4.4-2.4S19.4 17 21 17"
                              stroke="#8fc48c" stroke-width="1.7" stroke-linecap="round"/>
                        <path d="M4 12c2.2 0 2.2-2.4 4.4-2.4S10.6 12 12.8 12s2.2-2.4 4.4-2.4S19.4 12 21 12"
                              stroke="#c7e0c2" stroke-width="1.5" stroke-linecap="round" opacity=".8"/>
                        <circle cx="12" cy="5.5" r="2.2" stroke="#fff" stroke-width="1.6"/>
                    </svg>
                    <span>自然之音<small>NATURE SOUND</small></span>
                </a>

                <a class="side-item active" href="${pageContext.request.contextPath}/playlist?action=detail&id=${playlist.id}">
                    <span class="side-ico">▶</span>正在播放
                </a>
                <a class="side-item" href="${pageContext.request.contextPath}/playlist?action=list">
                    <span class="side-ico">◉</span>发现歌单
                </a>

                <div class="side-label">我的音乐</div>
                <a class="side-item" href="${pageContext.request.contextPath}/collect?action=my">
                    <span class="side-ico">♡</span>我喜欢的音乐
                </a>
                <a class="side-item" href="${pageContext.request.contextPath}/tag?action=list">
                    <span class="side-ico">♪</span>标签收藏
                </a>
                <a class="side-item" href="${pageContext.request.contextPath}/index.jsp">
                    <span class="side-ico">◷</span>历史播放
                </a>

                <div class="side-label">创建的歌单</div>
                <a class="side-item" href="${pageContext.request.contextPath}/playlist?action=add">
                    <span class="side-ico">＋</span>新建歌单
                </a>
                <a class="side-item" href="${pageContext.request.contextPath}/playlist?action=list">
                    <span class="side-ico">☰</span>${fn:escapeXml(playlist.title)}
                </a>

                <div class="side-foot">
                    自然声景 · 实时合成<br>
                    JDK 21 · Tomcat 11
                </div>
            </aside>

            <section class="stage">
                <div class="stage-float" aria-hidden="true">
                    <i style="--x:4%;  --s:8px;  --t:15s; --d:0s"></i>
                    <i style="--x:11%; --s:11px; --t:19s; --d:3s"></i>
                    <i style="--x:19%; --s:7px;  --t:13s; --d:7s"></i>
                    <i style="--x:27%; --s:10px; --t:17s; --d:1s"></i>
                    <i style="--x:35%; --s:8px;  --t:21s; --d:9s"></i>
                    <i style="--x:43%; --s:12px; --t:14s; --d:5s"></i>
                    <i style="--x:51%; --s:7px;  --t:18s; --d:11s"></i>
                    <i style="--x:59%; --s:10px; --t:16s; --d:2s"></i>
                    <i style="--x:67%; --s:8px;  --t:20s; --d:6s"></i>
                    <i style="--x:75%; --s:11px; --t:15s; --d:8s"></i>
                    <i style="--x:83%; --s:7px;  --t:19s; --d:4s"></i>
                    <i style="--x:91%; --s:10px; --t:17s; --d:10s"></i>
                    <i style="--x:97%; --s:8px;  --t:22s; --d:6s"></i>
                </div>
                <div class="stage-sweep" aria-hidden="true"></div>
                <div class="stage-top">
                    <a class="stage-back" href="${pageContext.request.contextPath}/playlist?action=list">‹ 返回列表</a>
                    <div class="stage-top-right">
                        <span class="stage-chip">${fn:escapeXml(playlist.tagName)}</span>
                        <c:choose>
                            <c:when test="${empty sessionScope.loginUser}">
                                <a class="stage-like" href="${pageContext.request.contextPath}/login.jsp">♡ 登录后收藏</a>
                            </c:when>
                            <c:otherwise>
                                <form action="${pageContext.request.contextPath}/collect" method="post" style="display:inline;margin:0;">
                                    <input type="hidden" name="action" value="toggle">
                                    <input type="hidden" name="id" value="${playlist.id}">
                                    <input type="hidden" name="from" value="detail">
                                    <input type="hidden" name="csrfToken" value="${csrfToken}">
                                    <c:choose>
                                        <c:when test="${playlist.collected}">
                                            <button type="submit" class="stage-like">♥ 已收藏</button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="submit" class="stage-like">♡ 收藏</button>
                                        </c:otherwise>
                                    </c:choose>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="stage-body">
                    <div class="stage-art">
                        <div class="art-frame">
                            <c:set var="coverKey" value="${playlist.cover}"/>
                            <%@ include file="/WEB-INF/inc/cover.jsp" %>
                            <span class="art-tag">${fn:escapeXml(playlist.tagName)}</span>
                        </div>
                        <div class="art-caption">${fn:escapeXml(playlist.title)}</div>
                    </div>

                    <div class="stage-info">
                        <div class="stage-eyebrow">NOW PLAYING · 自然声景</div>
                        <h1 id="npTitle">${fn:escapeXml(playlist.tagName)} · 清晨片段</h1>
                        <div class="stage-sub" id="npSub">点击底部播放，听一段自然之声</div>
                        <div class="stage-meta">
                            <span>创建者 · ${fn:escapeXml(playlist.creator)}</span>
                            <span>${playlist.collectCount} 人收藏</span>
                            <span>${fn:substring(playlist.createTime, 0, 10)}</span>
                        </div>
                        <div class="stage-desc">
                            ${empty playlist.description ? '这张歌单还没有填写简介。' : fn:escapeXml(playlist.description)}
                        </div>

                        <div class="lyric-head">声景片段 <span>· 点击切换</span></div>
                        <div class="lyric-list" id="npTracks"></div>
                    </div>
                </div>

                <div class="dock">
                    <div class="dock-progress">
                        <span id="npCurrent">00:00</span>
                        <input type="range" id="npSeek" min="0" max="100" value="0" aria-label="播放进度">
                        <span id="npDuration">04:12</span>
                    </div>
                    <div class="dock-row">
                        <div class="dock-song">
                            <div class="mini-art">
                                <c:set var="coverKey" value="${playlist.cover}"/>
                                <%@ include file="/WEB-INF/inc/cover.jsp" %>
                            </div>
                            <div>
                                <div class="mini-title">${fn:escapeXml(playlist.title)}</div>
                                <div class="mini-meta">${fn:escapeXml(playlist.creator)} · 自然声景</div>
                            </div>
                        </div>

                        <div class="dock-controls">
                            <button type="button" class="dock-icon" id="npPrev" aria-label="上一首">⏮</button>
                            <button type="button" class="dock-play" id="npPlay" aria-label="播放">
                                <svg id="npIconPlay" viewBox="0 0 24 24" aria-hidden="true"><path d="M8 5v14l11-7z"/></svg>
                                <svg id="npIconPause" viewBox="0 0 24 24" aria-hidden="true" style="display:none;"><path d="M6 5h4v14H6zM14 5h4v14h-4z"/></svg>
                            </button>
                            <button type="button" class="dock-icon" id="npNext" aria-label="下一首">⏭</button>
                        </div>

                        <div class="dock-extra">
                            <span class="dock-quality">自然音质</span>
                            <label class="dock-vol">♪
                                <input type="range" id="npVolume" min="0" max="100" value="60" aria-label="音量">
                            </label>
                        </div>
                    </div>
                </div>
            </section>
        </div>
    </c:otherwise>
</c:choose>
<script src="${pageContext.request.contextPath}/js/nature-player.js"></script>
</body>
</html>
