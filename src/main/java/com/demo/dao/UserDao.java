package com.demo.dao;

import com.demo.entity.User;
import com.demo.util.DBUtil;
import com.demo.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * 用户 DAO
 */
public class UserDao {

    /** 登录校验：用户名 + 密码，成功返回 User，失败返回 null */
    public User login(String username, String password) {
        String sql = "SELECT id, username, password, nickname, create_time FROM t_user WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = map(rs);
                    String stored = user.getPassword();
                    // 兼容两种存储：PBKDF2 哈希（新版项目升级后）与原始明文
                    boolean matched = PasswordUtil.isHashed(stored)
                            ? PasswordUtil.verify(password, stored)
                            : stored != null && stored.equals(password);
                    return matched ? user : null;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 用户名是否已存在 */
    public boolean existsByUsername(String username) {
        String sql = "SELECT 1 FROM t_user WHERE username = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** 注册，成功返回新用户主键，失败返回 -1 */
    public int register(User user) {
        String sql = "INSERT INTO t_user (username, password, nickname) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getNickname());
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    private User map(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setNickname(rs.getString("nickname"));
        u.setCreateTime(rs.getString("create_time"));
        return u;
    }
}
