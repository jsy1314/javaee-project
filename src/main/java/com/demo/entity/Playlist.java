package com.demo.entity;

/**
 * 歌单实体，对应表 t_playlist
 * tagName / tagColor 是联表查询带出来的冗余字段，方便页面直接展示。
 */
public class Playlist {
    private int id;
    private String title;
    private String description;
    private String creator;
    private int tagId;
    private String tagName;
    private String tagColor;
    private String cover;
    private String createTime;

    /** 当前登录用户是否已收藏，详情页使用 */
    private boolean collected;
    /** 收藏人数，列表页展示热度 */
    private int collectCount;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCreator() {
        return creator;
    }

    public void setCreator(String creator) {
        this.creator = creator;
    }

    public int getTagId() {
        return tagId;
    }

    public void setTagId(int tagId) {
        this.tagId = tagId;
    }

    public String getTagName() {
        return tagName;
    }

    public void setTagName(String tagName) {
        this.tagName = tagName;
    }

    public String getTagColor() {
        return tagColor;
    }

    public void setTagColor(String tagColor) {
        this.tagColor = tagColor;
    }

    public String getCover() {
        return cover;
    }

    public void setCover(String cover) {
        this.cover = cover;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }

    public boolean isCollected() {
        return collected;
    }

    public void setCollected(boolean collected) {
        this.collected = collected;
    }

    public int getCollectCount() {
        return collectCount;
    }

    public void setCollectCount(int collectCount) {
        this.collectCount = collectCount;
    }

    @Override
    public String toString() {
        return "Playlist{id=" + id + ", title='" + title + "', tagName='" + tagName + "'}";
    }
}
