# 自然之音 · 自然音乐歌单推荐与收藏系统

JavaEE 课程设计：基于 JSP + Servlet + DAO（MVC 分层）的自然音乐歌单系统。
功能：用户注册/登录、歌单管理、标签筛选、收藏管理、在线音乐播放。

## 技术栈
JavaEE 8（javax.*）/ Tomcat 9 / JDK 8或11 / Maven 3.8+ / MySQL 8 / JSP + JSTL

> 当前开发机实际运行版本为 JDK 21 + Tomcat 11 + Jakarta EE 10 + MySQL 9.7，
> 作为“AI 建议与技术基线冲突”案例记录在实验四、实验八；提交仓库前需按基线迁移。

## 本地启动
mysql -uroot -p < sql/song_db.sql
mvn clean package -DskipTests
将 target/ProjectSong.war 放入 Tomcat9 webapps，启动后访问 http://localhost:8080/ProjectSong/

## 部署
见 DEPLOY.md。

## 配对部署验证
（请填写：本项目已由 XXX 在 XXX 环境中独立部署成功，证据见其仓库 commit / 截图。）
