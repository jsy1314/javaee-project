<%@ page contentType="text/plain;charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  健康检查页：部署后访问 /health.jsp
  返回 200 与 OK 表示应用已启动；如数据库连接失败则返回 500。
--%>
<%@ page import="java.sql.Connection, java.sql.DriverManager" %>
<%
    String status = "OK";
    int code = 200;
    try {
        String url = System.getProperty("db.url",
                "jdbc:mysql://localhost:3306/song_db?useUnicode=true&characterEncoding=UTF-8");
        String user = System.getProperty("db.user", "root");
        String pwd = System.getProperty("db.password", "456258");
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, user, pwd)) {
            if (conn.isClosed()) {
                status = "DB_CLOSED";
                code = 500;
            }
        }
    } catch (Exception e) {
        status = "DB_ERROR: " + e.getMessage();
        code = 500;
    }
    response.setStatus(code);
    out.print(status);
%>
