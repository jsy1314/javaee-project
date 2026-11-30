# 自然之音 · 自然音乐歌单推荐与收藏系统

JavaEE 课程设计：基于 JSP + Servlet + DAO（MVC 分层）的自然音乐歌单系统，
功能覆盖 **用户注册/登录、歌单管理、标签筛选、收藏管理、首页推荐（占位）、在线音乐播放**。

## 技术栈

| 项 | 版本 |
|---|---|
| JDK | 21 |
| Tomcat | 11.0.21（Jakarta EE 10，`jakarta.*` 命名空间） |
| MySQL | 9.7 |
| 构建工具 | Maven 3.9.x（war 打包） |
| 视图 | JSP + JSTL 3.0 + 自写 CSS（无前端框架） |

## 目录结构

```
ProjectSong/
├── pom.xml                        Maven 配置（war 包，标准 Maven Web 目录结构）
├── sql/song_db.sql                建库 + 初始数据脚本
├── src/main/java/com/demo/
│   ├── entity/    User / Tag / Playlist / UserCollect
│   ├── util/      DBUtil（JDBC 连接工具，密码在常量里改）
│   ├── dao/       UserDao / TagDao / PlaylistDao / CollectDao
│   └── servlet/   Login / Register / Logout / Playlist / Collect / Tag
└── src/main/webapp/               ← Web 根目录（IDEA 自动识别为 Web 资源目录）
    ├── index.jsp                  首页（推荐歌单【占位】+ 最新收录 + 标签入口）
    ├── login.jsp / register.jsp   登录 / 注册
    ├── playlist/list|detail|add|mycollect.jsp
    ├── tag/list.jsp               标签墙 + 标签筛选
    ├── css/style.css              全站样式（含播放器样式）
    ├── js/nature-player.js        歌单详情页播放器（Web Audio 实时合成）
    └── WEB-INF/
        ├── web.xml                UTF-8 编码、错误页、会话配置
        ├── inc/header.jsp         公共导航（include）
        ├── inc/cover.jsp          8 种自然场景 SVG 封面（include）
        └── error/404|500.jsp      友好错误页
```

## 部署运行

### 一、IDEA 打开即跑（配置已预置）

工程里已经带好了 `.idea` 配置，**不用手动配 SDK、Artifact、Tomcat**。

1. **建库**（只需一次）：
   ```
   mysql -uroot -p < sql/song_db.sql
   ```
2. 如数据库密码不是 `456258`，修改 `src/main/java/com/demo/util/DBUtil.java` 中的 `PASSWORD` 常量。
3. **打开项目**：IDEA 菜单 `File → Open`，选中 **`ProjectSong_自然音乐歌单` 文件夹**
   （选文件夹本身，不是 zip，也不是它的上级目录）→ 弹窗选 **Open as Project** → 等右下角 Maven 导入完成。
4. **直接运行**：右上角运行配置下拉框选 **`Tomcat 11.0.21 - ProjectSong`**，点绿色三角 ▶。
5. 启动完成后访问 `http://localhost:8080/ProjectSong/`，演示账号 **admin / 123456**。

预置的配置内容：

| 文件 | 作用 |
|---|---|
| `.idea/misc.xml` | 项目 SDK 固定为 `21`（JDK 21.0.11），语言级别 JDK_21 |
| `.idea/runConfigurations/Tomcat_11_0_21___ProjectSong.xml` | Tomcat 11.0.21 本地运行，context `/ProjectSong`，端口 8080 |
| `.idea/artifacts/ProjectSong_war_exploded.xml` | 部署包 `ProjectSong:war exploded` |
| `ProjectSong.iml` | 源码根 `src/main/java` + Web facet（Web 根 `src/main/webapp`） |
| `.idea/compiler.xml` `.idea/encodings.xml` | 编译输出 `target/`，全项目 UTF-8 |

> **万一运行配置没出现**：打开 Maven 面板点刷新（🔄）重新导入一次，配置就会加载。
> **万一提示 `Artifact 'ProjectSong:war exploded' not found`**：`File → Project Structure → Artifacts`，
> 确认里面有一条 `ProjectSong:war exploded`（没有就点 `+` → `Web Application: Exploded` → `From Modules` 选 ProjectSong）。


### 二、命令行打包部署

```
mvn clean package
```
把 `target/ProjectSong.war` 拷进 Tomcat 的 `webapps/`，启动 Tomcat 即可。
（注：拷 war 前若 `webapps/ProjectSong/` 目录已存在且残缺，要先删掉该目录，
否则 Tomcat 会跳过重新解压，导致页面全 404。）


## 功能与路由

| 路由 | 说明 |
|---|---|
| `GET /` | 首页：推荐歌单（按收藏热度随机占位）+ 最新收录 |
| `/login` `/register` `/logout` | 登录、注册（含两次密码一致性校验）、退出 |
| `/playlist?action=list&keyword=` | 全部歌单 + 标题/简介关键词搜索 |
| `/playlist?action=detail&id=` | 歌单详情，展示收藏按钮状态 + 在线播放器 |
| `/playlist?action=add` | 新增歌单（标题必填，选标签和封面风格） |
| `/collect?action=toggle&id=` | 收藏 / 取消收藏（未登录跳登录页） |
| `/collect?action=my` | 我的收藏（联表查询，可取消收藏） |
| `/tag?action=list` | 标签墙（含各标签歌单数） |
| `/tag?action=filter&id=` | 按标签筛选歌单 |

## 数据库表

- `t_user` 用户（唯一用户名）
- `t_tag` 标签（8 种自然音色）
- `t_playlist` 歌单（`tag_id` 外键关联主标签）
- `t_collect` 收藏（`user_id + playlist_id` 唯一索引，防止重复收藏）

## 已知占位 / 扩展点

- **推荐算法**：首页"推荐歌单"目前按收藏数 + 随机排序占位，`PlaylistDao.findRecommend()` 是唯一入口，接入协同过滤等算法时不需要改页面。
- **音频播放**：已实现——歌单详情页可播放由浏览器实时合成的自然氛围音乐（环境底噪 + 轻音乐铺底），支持播放/暂停、上下曲、进度跳转、音量调节和点击曲目播放；无需额外 mp3 文件。若要换成真实音轨，只需在 `js/nature-player.js` 的 `TRACKS` 中加 `src` 字段并改用 `<audio>` 播放即可。
- **多标签**：一张歌单目前只挂一个主标签，扩展 `t_playlist_tag` 中间表即可支持多标签。
- **封面**：封面为内置 SVG 场景（8 种风格），未做图片上传。
