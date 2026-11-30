package com.demo.servlet;

import com.demo.dao.UserDao;
import com.demo.entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * 注册 Servlet
 * GET  -> 跳转注册页
 * POST -> 校验后写库，成功直接跳登录页
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String username = trim(req.getParameter("username"));
        String password = trim(req.getParameter("password"));
        String confirm = trim(req.getParameter("confirm"));
        String nickname = trim(req.getParameter("nickname"));

        if (username.isEmpty() || password.isEmpty()) {
            forwardError(req, resp, "用户名和密码都不能为空", username, nickname);
            return;
        }
        if (username.length() < 2 || username.length() > 30) {
            forwardError(req, resp, "用户名长度需在 2 ~ 30 个字符之间", username, nickname);
            return;
        }
        if (password.length() < 6) {
            forwardError(req, resp, "密码至少 6 位", username, nickname);
            return;
        }
        if (!password.equals(confirm)) {
            forwardError(req, resp, "两次输入的密码不一致", username, nickname);
            return;
        }
        if (userDao.existsByUsername(username)) {
            forwardError(req, resp, "该用户名已被注册，换一个试试", username, nickname);
            return;
        }
        if (nickname.isEmpty()) {
            nickname = username;
        }

        int id = userDao.register(new User(username, password, nickname));
        if (id <= 0) {
            forwardError(req, resp, "注册失败，请稍后再试", username, nickname);
            return;
        }

        // 注册成功，回到登录页并提示
        req.setAttribute("success", "注册成功，请使用新账号登录");
        req.setAttribute("username", username);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    private void forwardError(HttpServletRequest req, HttpServletResponse resp,
                              String msg, String username, String nickname)
            throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.setAttribute("username", username);
        req.setAttribute("nickname", nickname);
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
