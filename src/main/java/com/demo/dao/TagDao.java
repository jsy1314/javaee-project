package com.demo.dao;

import com.demo.entity.Tag;
import com.demo.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 标签 DAO
 */
public class TagDao {

    /** 查询全部标签 */
    public List<Tag> findAll() {
        String sql = "SELECT id, name, color FROM t_tag ORDER BY id";
        List<Tag> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(map(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** 按主键查询单个标签 */
    public Tag findById(int id) {
        String sql = "SELECT id, name, color FROM t_tag WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 统计某标签下的歌单数量 */
    public int countPlaylists(int tagId) {
        String sql = "SELECT COUNT(*) FROM t_playlist WHERE tag_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tagId);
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

    private Tag map(ResultSet rs) throws SQLException {
        return new Tag(rs.getInt("id"), rs.getString("name"), rs.getString("color"));
    }
}
