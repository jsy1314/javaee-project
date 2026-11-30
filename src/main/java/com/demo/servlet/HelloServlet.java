package com.demo.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;

/** 实验一：Servlet 请求响应示例（本机实际环境 Jakarta EE 10 / Tomcat 11） */
@WebServlet("/hello")
public class HelloServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("text/html;charset=UTF-8");
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        if (name == null || name.trim().isEmpty()) name = "JavaEE 学习者";
        String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><head><meta charset='UTF-8'><title>Hello Servlet</title></head>");
        out.println("<body style='font-family:Microsoft YaHei;padding:40px'>");
        out.println("<h1>Hello, " + name + "!</h1>");
        out.println("<p>服务器当前时间：" + now + "</p>");
        out.println("<p>Servlet 路径：/hello　方法：doGet</p>");
        out.println("<p>运行环境：JDK 21 + Tomcat 11 + Jakarta EE 10</p>");
        out.println("</body></html>");
    }
}
