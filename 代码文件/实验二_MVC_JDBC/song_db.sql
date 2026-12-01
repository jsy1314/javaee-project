-- =========================================================
-- 自然音乐歌单推荐与收藏系统  建库脚本
-- 环境：MySQL 9.x (MySQL 9.7)  字符集 utf8mb4
-- 执行：mysql -uroot -p < song_db.sql
-- =========================================================

DROP DATABASE IF EXISTS song_db;
CREATE DATABASE song_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE song_db;

-- ---------------- 用户表 ----------------
CREATE TABLE t_user (
    id          INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username    VARCHAR(30)  NOT NULL UNIQUE      COMMENT '登录名',
    password    VARCHAR(255) NOT NULL             COMMENT '密码（明文或PBKDF2哈希）',
    nickname    VARCHAR(50)  NOT NULL             COMMENT '昵称',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ---------------- 标签表 ----------------
CREATE TABLE t_tag (
    id   INT PRIMARY KEY AUTO_INCREMENT COMMENT '标签ID',
    name VARCHAR(30) NOT NULL UNIQUE     COMMENT '标签名',
    -- 自然音色标签可以带一个代表色，用于界面点缀
    color VARCHAR(20) DEFAULT '#7a9e7e'  COMMENT '标签颜色'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签表';

-- ---------------- 歌单表 ----------------
CREATE TABLE t_playlist (
    id          INT PRIMARY KEY AUTO_INCREMENT   COMMENT '歌单ID',
    title       VARCHAR(100) NOT NULL            COMMENT '歌单标题',
    description VARCHAR(500) DEFAULT ''          COMMENT '简介',
    creator     VARCHAR(50)  NOT NULL            COMMENT '创建者',
    tag_id      INT                              COMMENT '主标签ID',
    cover       VARCHAR(20)  DEFAULT 'forest'    COMMENT '封面风格',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    CONSTRAINT fk_playlist_tag FOREIGN KEY (tag_id) REFERENCES t_tag(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='歌单表';

-- ---------------- 收藏表 ----------------
CREATE TABLE t_collect (
    id          INT PRIMARY KEY AUTO_INCREMENT COMMENT '收藏ID',
    user_id     INT NOT NULL                   COMMENT '用户ID',
    playlist_id INT NOT NULL                   COMMENT '歌单ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    UNIQUE KEY uk_user_playlist (user_id, playlist_id),
    CONSTRAINT fk_collect_user     FOREIGN KEY (user_id)     REFERENCES t_user(id)     ON DELETE CASCADE,
    CONSTRAINT fk_collect_playlist FOREIGN KEY (playlist_id) REFERENCES t_playlist(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏表';

-- =========================================================
-- 初始数据
-- =========================================================
INSERT INTO t_user (username, password, nickname) VALUES
('admin', '123456', '管理员');

INSERT INTO t_tag (name, color) VALUES
('森林',   '#5b8c5a'),
('雨声',   '#5f7f9e'),
('海浪',   '#4f8fa3'),
('鸟鸣',   '#8a9a45'),
('溪流',   '#69a297'),
('风声',   '#9a8f7a'),
('篝火',   '#b5724f'),
('夜晚',   '#5d5b78');

INSERT INTO t_playlist (title, description, creator, tag_id, cover) VALUES
('清晨林间散步', '鸟鸣、露水与远处溪流的低语，适合一个人的早饭时间。', '管理员', 1, 'forest'),
('雨打窗台的午后', '窗外下着雨，屋里只有书页翻动的声音。', '管理员', 2, 'rain'),
('海浪与贝壳', '把海边的白噪音装进口袋，写论文时循环。', '管理员', 3, 'ocean'),
('油菜花田的鸟', '三月的田埂，麻雀和风一起穿过耳朵。', '管理员', 4, 'field'),
('山涧溪流', '潺潺水声由远及近，适合闭眼做一次深呼吸。', '管理员', 5, 'stream'),
('山顶的风', '风从耳边掠过的声音，比任何音乐都辽阔。', '管理员', 6, 'wind'),
('木柴噼啪的夜晚', '篝火、虫鸣和一点点烟味，露营专属。', '管理员', 7, 'fire'),
('深夜虫鸣', '失眠的时候，让夏夜的草丛替你数绵羊。', '管理员', 8, 'night');

INSERT INTO t_collect (user_id, playlist_id) VALUES (1, 1), (1, 3);
