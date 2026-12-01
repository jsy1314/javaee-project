package com.demo.servlet;

import com.demo.dao.CollectDao;
import com.demo.dao.PlaylistDao;
import com.demo.dao.TagDao;
import com.demo.entity.Playlist;
import com.demo.entity.Tag;
import com.demo.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 歌单 Servlet，用 action 参数区分业务：
 *   /playlist?action=list      全部歌单
 *   /playlist?action=detail&id= 歌单详情
 *   /playlist?action=add       新增歌单（GET 显示表单 / POST 提交）
 */
@WebServlet("/playlist")
public class PlaylistServlet extends HttpServlet {

    private final PlaylistDao playlistDao = new PlaylistDao();
    private final TagDao tagDao = new TagDao();
    private final CollectDao collectDao = new CollectDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        if (action == null) {
            action = "list";
        }
        switch (action) {
            case "detail" -> detail(req, resp);
            case "add" -> showAddForm(req, resp);
            default -> list(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if ("add".equals(action)) {
            add(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/playlist?action=list");
        }
    }

    /** 全部歌单，支持关键词搜索 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        List<Playlist> list;
        if (keyword != null && !keyword.trim().isEmpty()) {
            list = playlistDao.search(keyword.trim());
            req.setAttribute("keyword", keyword.trim());
        } else {
            list = playlistDao.findAll();
        }
        req.setAttribute("playlistList", list);
        req.getRequestDispatcher("/playlist/list.jsp").forward(req, resp);
    }

    /** 歌单详情，同时告诉页面当前用户是否已收藏 */
    private void detail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int id = parseInt(req.getParameter("id"), 0);
        Playlist playlist = playlistDao.findById(id);
        if (playlist == null) {
            req.setAttribute("error", "歌单不存在或已被删除");
            list(req, resp);
            return;
        }

        User user = (User) req.getSession().getAttribute("loginUser");
        if (user != null) {
            playlist.setCollected(collectDao.exists(user.getId(), id));
        }
        req.setAttribute("playlist", playlist);
        req.getRequestDispatcher("/playlist/detail.jsp").forward(req, resp);
    }

    /** 显示新增表单，带上标签下拉框数据 */
    private void showAddForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setAttribute("tagList", tagDao.findAll());
        req.getRequestDispatcher("/playlist/add.jsp").forward(req, resp);
    }

    /** 提交新增歌单 */
    private void add(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String title = trim(req.getParameter("title"));
        String description = trim(req.getParameter("description"));
        String cover = trim(req.getParameter("cover"));
        int tagId = parseInt(req.getParameter("tagId"), 0);

        if (title.isEmpty()) {
            req.setAttribute("error", "歌单标题不能为空");
            req.setAttribute("tagList", tagDao.findAll());
            req.getRequestDispatcher("/playlist/add.jsp").forward(req, resp);
            return;
        }

        User user = (User) req.getSession().getAttribute("loginUser");
        String creator = user == null ? "游客" : user.getNickname();

        Playlist p = new Playlist();
        p.setTitle(title);
        p.setDescription(description);
        p.setCreator(creator);
        p.setTagId(tagId);
        p.setCover(cover.isEmpty() ? "forest" : cover);

        int newId = playlistDao.insert(p);
        if (newId <= 0) {
            req.setAttribute("error", "保存失败，请检查数据库连接");
            req.setAttribute("tagList", tagDao.findAll());
            req.getRequestDispatcher("/playlist/add.jsp").forward(req, resp);
            return;
        }

        // 新增成功直接跳到详情页，用户可立刻收藏
        req.getSession().setAttribute("flash", "歌单创建成功");
        resp.sendRedirect(req.getContextPath() + "/playlist?action=detail&id=" + newId);
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (NumberFormatException e) {
            return def;
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
