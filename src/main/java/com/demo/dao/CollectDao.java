package com.demo.dao;

import com.demo.entity.Playlist;
import com.demo.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 收藏 DAO（t_collect 关联表）
 */
public class CollectDao {

    /** 添加收藏（已存在时因唯一索引冲突返回 false） */
    public boolean add(int userId, int playlistId) {
        String sql = "INSERT INTO t_collect (user_id, playlist_id) VALUES (?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, playlistId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            // 唯一索引 uk_user_playlist 冲突，说明已经收藏过
            System.out.println("收藏失败（可能已收藏）：" + e.getMessage());
        }
        return false;
    }

    /** 取消收藏 */
    public boolean remove(int userId, int playlistId) {
        String sql = "DELETE FROM t_collect WHERE user_id = ? AND playlist_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, playlistId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** 是否已收藏 */
    public boolean exists(int userId, int playlistId) {
        String sql = "SELECT 1 FROM t_collect WHERE user_id = ? AND playlist_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, playlistId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** 我的收藏（联表取出歌单信息） */
    public List<Playlist> findByUser(int userId) {
        String sql =
                "SELECT p.id, p.title, p.description, p.creator, p.tag_id, p.cover, p.create_time, "
              + "       t.name AS tag_name, t.color AS tag_color, c.create_time AS collect_time, "
              + "       (SELECT COUNT(*) FROM t_collect c2 WHERE c2.playlist_id = p.id) AS collect_count "
              + "  FROM t_collect c "
              + "  JOIN t_playlist p ON c.playlist_id = p.id "
              + "  LEFT JOIN t_tag t ON p.tag_id = t.id "
              + " WHERE c.user_id = ? ORDER BY c.id DESC";
        List<Playlist> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Playlist p = new Playlist();
                    p.setId(rs.getInt("id"));
                    p.setTitle(rs.getString("title"));
                    p.setDescription(rs.getString("description"));
                    p.setCreator(rs.getString("creator"));
                    p.setTagId(rs.getInt("tag_id"));
                    p.setTagName(rs.getString("tag_name"));
                    p.setTagColor(rs.getString("tag_color"));
                    p.setCover(rs.getString("cover"));
                    p.setCreateTime(rs.getString("collect_time"));
                    p.setCollectCount(rs.getInt("collect_count"));
                    p.setCollected(true);
                    list.add(p);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** 某用户收藏总数 */
    public int countByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM t_collect WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
}
