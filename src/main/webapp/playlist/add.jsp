<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="page" value="add"/>
<c:set var="title" value="新建歌单"/>
<%@ include file="/WEB-INF/inc/header.jsp" %>

<main class="wrap" style="max-width:720px;">
    <div class="page-head">
        <div>
            <div class="eyebrow">New Playlist</div>
            <h1>新建歌单</h1>
            <p>给这张歌单起个名字，选一个最贴近的自然音色</p>
        </div>
    </div>

    <c:if test="${empty sessionScope.loginUser}">
        <div class="alert alert-info">
            <span>i</span>
            <span>当前未登录，歌单会以「游客」身份记录。<a href="${pageContext.request.contextPath}/login.jsp">去登录</a></span>
        </div>
    </c:if>

    <c:if test="${not empty error}">
        <div class="alert alert-error"><span>!</span><span>${fn:escapeXml(error)}</span></div>
    </c:if>

    <form class="form-card" action="${pageContext.request.contextPath}/playlist" method="post" autocomplete="off">
        <input type="hidden" name="action" value="add">

        <div class="field">
            <label for="title">歌单标题 <span style="color:#a8553f;">*</span></label>
            <input type="text" id="title" name="title" maxlength="100"
                   placeholder="例如：雨后的山林小径" required>
        </div>

        <div class="field">
            <label for="description">简介</label>
            <textarea id="description" name="description" maxlength="500"
                      placeholder="描述一下这张歌单适合什么场景听"></textarea>
            <div class="hint">最多 500 字</div>
        </div>

        <div class="field">
            <label for="tagId">主标签</label>
            <select id="tagId" name="tagId">
                <option value="0">-- 未分类 --</option>
                <c:forEach var="t" items="${tagList}">
                    <option value="${t.id}">${fn:escapeXml(t.name)}</option>
                </c:forEach>
            </select>
        </div>

        <div class="field">
            <label>封面风格</label>
            <div style="display:flex;gap:10px;flex-wrap:wrap;">
                <c:forEach var="opt" items="forest,rain,ocean,field,stream,wind,fire,night" varStatus="st">
                    <label class="cover-pick" style="cursor:pointer;">
                        <input type="radio" name="cover" value="${opt}" ${st.first ? 'checked' : ''}
                               style="display:none;">
                        <span class="cover-box">
                            <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice" style="width:84px;height:52px;display:block;border-radius:8px;">
                                <c:choose>
                                    <c:when test="${opt eq 'forest'}"><rect width="300" height="130" fill="#eef2e7"/><path d="M0 108h300v22H0z" fill="#dfe8d6"/><g fill="#9cb890"><path d="M52 108 72 58l20 50z"/><path d="M96 108 118 50l22 58z"/><path d="M148 108 164 70l16 38z"/><path d="M186 108 208 54l22 54z"/><path d="M240 108 256 74l16 34z"/></g></c:when>
                                    <c:when test="${opt eq 'rain'}"><rect width="300" height="130" fill="#e7ecef"/><g fill="#d3dde3"><ellipse cx="112" cy="34" rx="52" ry="20"/><ellipse cx="162" cy="28" rx="40" ry="17"/></g><g stroke="#9db4c2" stroke-width="3" stroke-linecap="round"><path d="M60 54l-6 30"/><path d="M112 52l-6 30"/><path d="M164 54l-6 30"/><path d="M216 52l-6 30"/></g></c:when>
                                    <c:when test="${opt eq 'ocean'}"><rect width="300" height="130" fill="#e2eef1"/><path d="M0 78c30-9 52 9 82 0s52 9 82 0 52 9 86 0v52H0z" fill="#c3dde3"/><path d="M0 100c30-8 52 8 82 0s52 8 82 0 52 8 86 0v30H0z" fill="#8db9c5"/></c:when>
                                    <c:when test="${opt eq 'field'}"><rect width="300" height="130" fill="#f2f0e0"/><path d="M0 86c40-14 72 10 118 0s86-16 182 2v42H0z" fill="#e4e2c2"/><g stroke="#6f7f5f" stroke-width="3" fill="none"><path d="M96 40c6-6 12-6 18 0"/><path d="M114 40c6-6 12-6 18 0"/></g></c:when>
                                    <c:when test="${opt eq 'stream'}"><rect width="300" height="130" fill="#eaf1ec"/><path d="M0 0h300v58c-48 10-92-8-150 4S48 74 0 64z" fill="#dbe7d8"/><path d="M0 58c52 12 96-8 152 2s96 12 148-2v26c-52 12-96-6-150 2S52 96 0 84z" fill="#bfdbe0"/><path d="M0 84c52 12 96-6 152 2s96 12 148-2v46H0z" fill="#a9cfd6"/></c:when>
                                    <c:when test="${opt eq 'wind'}"><rect width="300" height="130" fill="#f1f2ec"/><path d="M0 96l70-46 54 34 62-42 60 38 54-24v70H0z" fill="#dfe4d8"/><g stroke="#9aa89a" stroke-width="3" fill="none"><path d="M28 46c22-10 44-10 66 0"/><path d="M40 60c26-11 52-11 78 0"/></g></c:when>
                                    <c:when test="${opt eq 'fire'}"><rect width="300" height="130" fill="#efeae2"/><path d="M150 40c14 18 26 26 26 42a26 26 0 0 1-52 0c0-12 8-16 10-26 6 6 10 8 12 14 4-8 4-18 4-30z" fill="#c98a4f"/><path d="M150 62c8 11 14 16 14 24a14 14 0 0 1-28 0c0-7 5-9 6-15 3 4 5 5 8 9 0-6 0-12 0-18z" fill="#e7b56d"/></c:when>
                                    <c:otherwise><rect width="300" height="130" fill="#e5e6ee"/><circle cx="228" cy="38" r="17" fill="#eae4d2"/><path d="M0 96c40-16 74 8 116-2s70-14 184 4v32H0z" fill="#c9cbda"/><path d="M0 112c50-10 90 6 140 0s92-8 160 4v14H0z" fill="#b1b4c7"/></c:otherwise>
                                </c:choose>
                            </svg>
                            <span class="cover-name">
                                <c:choose>
                                    <c:when test="${opt eq 'forest'}">森林</c:when>
                                    <c:when test="${opt eq 'rain'}">雨声</c:when>
                                    <c:when test="${opt eq 'ocean'}">海浪</c:when>
                                    <c:when test="${opt eq 'field'}">田野</c:when>
                                    <c:when test="${opt eq 'stream'}">溪流</c:when>
                                    <c:when test="${opt eq 'wind'}">风声</c:when>
                                    <c:when test="${opt eq 'fire'}">篝火</c:when>
                                    <c:otherwise>夜晚</c:otherwise>
                                </c:choose>
                            </span>
                        </span>
                    </label>
                </c:forEach>
            </div>
        </div>

        <div style="display:flex;gap:12px;margin-top:26px;">
            <button type="submit" class="btn">创建歌单</button>
            <a href="${pageContext.request.contextPath}/playlist?action=list" class="btn btn-ghost">取消</a>
        </div>
    </form>
</main>

<footer class="footer">
    <span>自然之音 · JavaEE 课程设计</span>
    <span>JDK 21 / Tomcat 11 / MySQL 9</span>
</footer>

<style>
    .cover-box {
        display: block;
        padding: 5px;
        border: 1px solid var(--line);
        border-radius: 10px;
        background: #fff;
        transition: border-color .16s, box-shadow .16s;
    }

    .cover-name {
        display: block;
        text-align: center;
        font-size: 12px;
        color: var(--ink-soft);
        margin-top: 3px;
        line-height: 1.4;
    }

    .cover-pick input:checked + .cover-box {
        border-color: var(--green);
        box-shadow: 0 0 0 2px rgba(91, 140, 90, .18);
    }

    .cover-pick input:checked + .cover-box .cover-name {
        color: var(--green-deep);
        font-weight: 600;
    }
</style>
</body>
</html>
