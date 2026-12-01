# DEPLOY.md — 自然之音歌单系统部署说明

## 1. 环境前提
- JDK 8 或 11（课程基线；当前开发机为 JDK 21，生产部署请切换）
- Maven 3.8+
- Tomcat 9（Servlet 4.0 / JSP 2.3）
- MySQL 8（utf8mb4）

## 2. 数据库初始化
mysql -uroot -p < sql/song_db.sql

## 3. 构建
mvn clean package -DskipTests

## 4. 部署（本机 Tomcat）
copy target\ProjectSong.war %CATALINA_HOME%\webapps\
%CATALINA_HOME%\bin\startup.bat

## 5. Docker 一键启动
docker compose --env-file .env up -d --build

## 6. 验证访问
http://localhost:8080/ProjectSong/
演示账号 admin / 123456

## 7. 故障分支
- 8080 端口冲突：修改 conf/server.xml 的 Connector port
- WAR 未解压：停止 Tomcat，删除 webapps/ProjectSong 目录后重启
- 数据库连接失败：检查 DBUtil 常量或环境变量，确认 MySQL 8 已启动
- 上下文路径错误：确认 WAR 文件名与访问路径一致
