package com.demo.servlet;

import com.demo.dao.PlaylistDao;
import com.demo.dao.TagDao;
import com.demo.entity.Tag;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 标签 Servlet
 *   /tag?action=list            标签墙（每个标签下的歌单数）
 *   /tag?action=filter&id=xxx   按标签筛选歌单
 */
@WebServlet("/tag")
public class TagServlet extends HttpServlet {

    private final TagDao tagDao = new TagDao();
    private final PlaylistDao playlistDao = new PlaylistDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("filter".equals(action)) {
            filter(req, resp);
        } else {
            list(req, resp);
        }
    }

    /** 标签墙：全部标签 + 各自歌单数量 */
    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setAttribute("tagList", tagDao.findAll());
        req.getRequestDispatcher("/tag/list.jsp").forward(req, resp);
    }

    /** 按标签筛选歌单 */
    private void filter(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int tagId = parseInt(req.getParameter("id"), 0);
        Tag tag = tagDao.findById(tagId);
        if (tag == null) {
            req.setAttribute("error", "标签不存在");
            list(req, resp);
            return;
        }
        List<com.demo.entity.Playlist> list = playlistDao.findByTag(tagId);
        req.setAttribute("tag", tag);
        req.setAttribute("tagList", tagDao.findAll());
        req.setAttribute("playlistList", list);
        req.getRequestDispatcher("/tag/list.jsp").forward(req, resp);
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (NumberFormatException e) {
            return def;
        }
    }
}
