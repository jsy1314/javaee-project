package com.demo.entity;

/**
 * 收藏实体，对应表 t_collect（用户 - 歌单 的关联表）
 */
public class UserCollect {
    private int id;
    private int userId;
    private int playlistId;
    private String createTime;

    /** 联表展示用 */
    private String playlistTitle;

    public UserCollect() {
    }

    public UserCollect(int userId, int playlistId) {
        this.userId = userId;
        this.playlistId = playlistId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getPlaylistId() {
        return playlistId;
    }

    public void setPlaylistId(int playlistId) {
        this.playlistId = playlistId;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }

    public String getPlaylistTitle() {
        return playlistTitle;
    }

    public void setPlaylistTitle(String playlistTitle) {
        this.playlistTitle = playlistTitle;
    }

    @Override
    public String toString() {
        return "UserCollect{userId=" + userId + ", playlistId=" + playlistId + "}";
    }
}
