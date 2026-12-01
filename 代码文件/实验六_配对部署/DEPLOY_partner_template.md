# 搭档项目部署记录模板（请替换为真实搭档信息）

- 搭档姓名：________
- 仓库 URL：________
- 部署环境：Windows 11 / JDK 8 或 11 / Maven 3.8+ / Tomcat 9 / MySQL 8
- 构建命令：`mvn clean package -DskipTests`
- 数据库初始化：`mysql -uroot -p < sql/xxx.sql`
- 部署命令：将 `target/xxx.war` 复制到 `$CATALINA_HOME/webapps/`，启动 Tomcat
- 验证 URL：`http://<本机IP>:8080/<上下文路径>/`
- 预判卡点 / 实际卡点：见实验六报告表格
- 可复现性评分：____ / 5
