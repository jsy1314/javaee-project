<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
    歌单封面插图占位：根据 cover 字段画不同的自然场景（纯 SVG，无需图片资源）
    使用方式：<c:set var="coverKey" value="${playlist.cover}"/> <%@ include file="/WEB-INF/inc/cover.jsp" %>
--%>
<c:set var="ck" value="${empty coverKey ? 'forest' : coverKey}"/>
<c:choose>
    <%-- 森林 --%>
    <c:when test="${ck eq 'forest'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#eef2e7"/>
            <circle cx="232" cy="34" r="20" fill="#f3e6c8"/>
            <path d="M0 108h300v22H0z" fill="#dfe8d6"/>
            <g fill="#9cb890">
                <path d="M52 108 72 58l20 50z"/>
                <path d="M96 108 118 50l22 58z"/>
                <path d="M148 108 164 70l16 38z"/>
                <path d="M186 108 208 54l22 54z"/>
                <path d="M240 108 256 74l16 34z"/>
            </g>
            <g fill="#c3d6b8" opacity=".85">
                <path d="M60 108 72 74l12 34z"/>
                <path d="M104 108 118 66l14 42z"/>
                <path d="M194 108 208 70l14 38z"/>
            </g>
            <g stroke="#7f9b74" stroke-width="1.6" fill="none" opacity=".8">
                <path d="M22 96c8-5 16-5 24 0"/><path d="M40 88c8-5 16-5 24 0"/>
            </g>
        </svg>
    </c:when>

    <%-- 雨 --%>
    <c:when test="${ck eq 'rain'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#e7ecef"/>
            <g fill="#d3dde3">
                <ellipse cx="112" cy="34" rx="52" ry="20"/>
                <ellipse cx="162" cy="28" rx="40" ry="17"/>
                <ellipse cx="72" cy="28" rx="30" ry="14"/>
            </g>
            <g stroke="#9db4c2" stroke-width="1.7" stroke-linecap="round" opacity=".85">
                <path d="M60 54l-6 16"/><path d="M86 62l-6 16"/><path d="M112 52l-6 16"/>
                <path d="M138 64l-6 16"/><path d="M164 54l-6 16"/><path d="M190 60l-6 16"/>
                <path d="M216 52l-6 16"/><path d="M74 84l-6 16"/><path d="M124 88l-6 16"/>
                <path d="M176 84l-6 16"/><path d="M228 86l-6 16"/><path d="M46 82l-6 16"/>
            </g>
            <path d="M0 116h300v14H0z" fill="#dbe3e8"/>
            <g stroke="#b9c9d3" stroke-width="1.4" fill="none">
                <ellipse cx="90" cy="122" rx="12" ry="2.2"/>
                <ellipse cx="180" cy="126" rx="16" ry="2.4"/>
                <ellipse cx="248" cy="120" rx="9" ry="2"/>
            </g>
        </svg>
    </c:when>

    <%-- 海浪 --%>
    <c:when test="${ck eq 'ocean'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#e2eef1"/>
            <circle cx="70" cy="40" r="18" fill="#f0e2c4" opacity=".9"/>
            <path d="M0 78c30-9 52 9 82 0s52 9 82 0 52 9 86 0v52H0z" fill="#c3dde3"/>
            <path d="M0 92c30-8 52 8 82 0s52 8 82 0 52 8 86 0v38H0z" fill="#a8ccd5"/>
            <path d="M0 106c30-7 52 7 82 0s52 7 82 0 52 7 86 0v24H0z" fill="#8db9c5"/>
            <g fill="none" stroke="#fff" stroke-width="1.6" opacity=".7">
                <path d="M40 86c10-4 18-4 28 0"/>
                <path d="M150 88c10-4 18-4 28 0"/>
                <path d="M96 100c10-4 18-4 28 0"/>
            </g>
        </svg>
    </c:when>

    <%-- 田野 / 鸟 --%>
    <c:when test="${ck eq 'field'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#f2f0e0"/>
            <path d="M0 86c40-14 72 10 118 0s86-16 182 2v42H0z" fill="#e4e2c2"/>
            <path d="M0 104c50-10 88 8 138 0s96-10 162 4v22H0z" fill="#d6d8a8"/>
            <g stroke="#8b9a6b" stroke-width="1.5" fill="none" stroke-linecap="round">
                <path d="M40 118v-16"/><path d="M34 106c4-3 8-3 12 0"/>
                <path d="M120 120v-18"/><path d="M113 106c5-3 9-3 14 0"/>
                <path d="M232 118v-15"/><path d="M226 107c4-3 8-3 12 0"/>
            </g>
            <g fill="none" stroke="#6f7f5f" stroke-width="1.6" stroke-linecap="round">
                <path d="M96 40c6-6 12-6 18 0"/>
                <path d="M114 40c6-6 12-6 18 0"/>
                <path d="M196 54c5-5 10-5 15 0"/>
                <path d="M211 54c5-5 10-5 15 0"/>
            </g>
        </svg>
    </c:when>

    <%-- 溪流 --%>
    <c:when test="${ck eq 'stream'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#eaf1ec"/>
            <path d="M0 0h300v58c-48 10-92-8-150 4S48 74 0 64z" fill="#dbe7d8"/>
            <path d="M0 58c52 12 96-8 152 2s96 12 148-2v26c-52 12-96-6-150 2S52 96 0 84z" fill="#bfdbe0"/>
            <path d="M0 84c52 12 96-6 152 2s96 12 148-2v46H0z" fill="#a9cfd6"/>
            <g stroke="#fff" stroke-width="1.8" fill="none" stroke-linecap="round" opacity=".85">
                <path d="M50 70c14-4 26-4 40 0"/>
                <path d="M140 66c14-4 26-4 40 0"/>
                <path d="M96 94c16-5 30-5 46 0"/>
                <path d="M210 96c14-4 26-4 38 0"/>
            </g>
            <g fill="#9cb08e">
                <ellipse cx="40" cy="112" rx="20" ry="8"/>
                <ellipse cx="256" cy="114" rx="24" ry="9"/>
            </g>
        </svg>
    </c:when>

    <%-- 风 --%>
    <c:when test="${ck eq 'wind'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#f1f2ec"/>
            <path d="M0 96l70-46 54 34 62-42 60 38 54-24v70H0z" fill="#dfe4d8"/>
            <path d="M0 108l70-26 54 18 62-22 60 20 54-12v44H0z" fill="#cbd4c4"/>
            <g stroke="#9aa89a" stroke-width="1.7" fill="none" stroke-linecap="round">
                <path d="M28 46c22-10 44-10 66 0"/>
                <path d="M40 60c26-11 52-11 78 0"/>
                <path d="M150 34c20-9 40-9 60 0"/>
            </g>
            <circle cx="236" cy="30" r="15" fill="#f0e4c6" opacity=".9"/>
        </svg>
    </c:when>

    <%-- 篝火 --%>
    <c:when test="${ck eq 'fire'}">
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#efeae2"/>
            <circle cx="150" cy="92" r="52" fill="#f6e7cf" opacity=".7"/>
            <g fill="#d8c7ae">
                <path d="M96 108l108-10 4 8-108 10z"/>
                <path d="M96 100l108 10 2-8-108-10z"/>
            </g>
            <path d="M150 40c14 18 26 26 26 42a26 26 0 0 1-52 0c0-12 8-16 10-26 6 6 10 8 12 14 4-8 4-18 4-30z"
                  fill="#c98a4f"/>
            <path d="M150 62c8 11 14 16 14 24a14 14 0 0 1-28 0c0-7 5-9 6-15 3 4 5 5 8 9 0-6 0-12 0-18z"
                  fill="#e7b56d"/>
        </svg>
    </c:when>

    <%-- 夜晚 --%>
    <c:otherwise>
        <svg viewBox="0 0 300 130" preserveAspectRatio="xMidYMid slice">
            <rect width="300" height="130" fill="#e5e6ee"/>
            <circle cx="228" cy="38" r="17" fill="#eae4d2"/>
            <circle cx="220" cy="34" r="15" fill="#e5e6ee"/>
            <g fill="#b9bccd">
                <circle cx="60" cy="30" r="2.2"/><circle cx="104" cy="48" r="1.8"/>
                <circle cx="146" cy="26" r="2"/><circle cx="186" cy="54" r="1.6"/>
                <circle cx="40" cy="62" r="1.6"/><circle cx="260" cy="66" r="1.8"/>
                <circle cx="122" cy="68" r="1.5"/>
            </g>
            <path d="M0 96c40-16 74 8 116-2s70-14 184 4v32H0z" fill="#c9cbda"/>
            <path d="M0 112c50-10 90 6 140 0s92-8 160 4v14H0z" fill="#b1b4c7"/>
            <g stroke="#9698ab" stroke-width="1.5" fill="none" stroke-linecap="round">
                <path d="M74 108v-12"/><path d="M70 100c3-2 6-2 9 0"/>
                <path d="M214 110v-11"/><path d="M210 103c3-2 6-2 9 0"/>
            </g>
        </svg>
    </c:otherwise>
</c:choose>
