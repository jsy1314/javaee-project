package com.demo.servlet;

import com.demo.dao.CollectDao;
import com.demo.entity.Playlist;
import com.demo.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/**
 * 收藏 Servlet
 *   /collect?action=toggle&id=xxx  收藏 / 取消收藏（详情页按钮）
 *   /collect?action=my             我的收藏
 */
@WebServlet("/collect")
public class CollectServlet extends HttpServlet {

    private final CollectDao collectDao = new CollectDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("my".equals(action)) {
            my(req, resp);
        } else if ("toggle".equals(action)) {
            toggle(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/collect?action=my");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }

    /** 我的收藏列表 */
    private void my(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = currentUser(req);
        if (user == null) {
            req.getSession().setAttribute("flash", "请先登录后再查看收藏");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        List<Playlist> list = collectDao.findByUser(user.getId());
        req.setAttribute("collectList", list);
        req.getRequestDispatcher("/playlist/mycollect.jsp").forward(req, resp);
    }

    /** 收藏 / 取消收藏，操作完回到来源页 */
    private void toggle(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User user = currentUser(req);
        int playlistId = parseInt(req.getParameter("id"), 0);

        if (user == null) {
            req.getSession().setAttribute("flash", "请先登录后再收藏");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        if (playlistId <= 0) {
            resp.sendRedirect(req.getContextPath() + "/playlist?action=list");
            return;
        }

        if (collectDao.exists(user.getId(), playlistId)) {
            collectDao.remove(user.getId(), playlistId);
            req.getSession().setAttribute("flash", "已取消收藏");
        } else {
            collectDao.add(user.getId(), playlistId);
            req.getSession().setAttribute("flash", "已加入我的收藏");
        }

        String from = req.getParameter("from");
        if ("my".equals(from)) {
            resp.sendRedirect(req.getContextPath() + "/collect?action=my");
        } else {
            resp.sendRedirect(req.getContextPath() + "/playlist?action=detail&id=" + playlistId);
        }
    }

    private User currentUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (User) session.getAttribute("loginUser");
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (NumberFormatException e) {
            return def;
        }
    }
}
