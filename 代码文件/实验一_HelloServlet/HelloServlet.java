package com.demo.servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;

/** 实验一：Servlet 生命周期与请求响应模型示例（JavaEE8 / javax.*） */
@WebServlet("/hello")
public class HelloServlet extends HttpServlet {

    @Override
    public void init() throws ServletException {
        System.out.println("[HelloServlet] init: Servlet 初始化完成");
    }

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        System.out.println("[HelloServlet] service: 进入 service，准备分发请求");
        super.service(req, resp);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("text/html;charset=UTF-8");
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        if (name == null || name.trim().isEmpty()) {
            name = "JavaEE8 学习者";
        }
        String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><head><meta charset='UTF-8'><title>Hello Servlet</title></head>");
        out.println("<body><h1>Hello, " + name + "!</h1>");
        out.println("<p>服务器当前时间：" + now + "</p>");
        out.println("<p>本项目使用 JavaEE8 / javax.*，部署在 Tomcat9。</p></body></html>");
    }

    @Override
    public void destroy() {
        System.out.println("[HelloServlet] destroy: Servlet 即将销毁");
    }
}
