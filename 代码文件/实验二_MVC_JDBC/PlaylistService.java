package com.demo.service;

import com.demo.dao.PlaylistDao;
import com.demo.entity.Playlist;

import java.util.List;

/** 实验二补充：Service 层业务校验示例（课程基线 JavaEE8） */
public class PlaylistService {

    private final PlaylistDao playlistDao = new PlaylistDao();

    /** 新增歌单：标题非空且长度不超过 100，简介不超过 500 */
    public int addPlaylist(Playlist p) {
        if (p == null || p.getTitle() == null || p.getTitle().trim().isEmpty()) {
            throw new IllegalArgumentException("歌单标题不能为空");
        }
        if (p.getTitle().trim().length() > 100) {
            throw new IllegalArgumentException("歌单标题不能超过 100 个字符");
        }
        if (p.getDescription() != null && p.getDescription().length() > 500) {
            throw new IllegalArgumentException("歌单简介不能超过 500 个字符");
        }
        return playlistDao.insert(p);
    }

    public List<Playlist> listAll() {
        return playlistDao.findAll();
    }
}
