package com.library.dao;
import java.util.HashSet;
import java.util.Set;

import com.library.model.User;
import java.sql.*;
import java.util.*;

public class UserDAO {

    public User authenticate(String username, String password) {
        username = username.trim();
        password = password.trim();
        String sql = "SELECT * FROM users WHERE BINARY username=? AND BINARY password=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapUser(rs);   // now uses shared mapUser (includes password)
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<User> getAllStudents() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role='student' " +
                "ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapUser(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get a single student by their ID
    public User getStudentById(int id) {
        String sql = "SELECT * FROM users WHERE id = ? AND role = 'student'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Search students by name, username or email
    public List<User> searchStudents(String keyword) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role='student' " +
                "AND (full_name LIKE ? OR username LIKE ? OR email LIKE ?) " +
                "ORDER BY full_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String k = "%" + keyword + "%";
            ps.setString(1, k); ps.setString(2, k); ps.setString(3, k);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapUser(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get member details with borrow info for admin dashboard
    public List<Map<String, Object>> getMemberDetails(String keyword) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql =
                "SELECT u.id, u.username, u.full_name, u.email, u.created_at, u.password, " +
                        "(SELECT COUNT(*) FROM borrow_records br " +
                        " WHERE br.user_id=u.id AND br.return_date IS NULL) AS active_borrows, " +
                        "(SELECT COALESCE(SUM(fine_amount),0) FROM borrow_records br2 " +
                        " WHERE br2.user_id=u.id AND br2.fine_paid=FALSE " +
                        " AND br2.return_date IS NOT NULL) AS unpaid_fine " +
                        "FROM users u WHERE u.role='student' " +
                        "AND (u.full_name LIKE ? OR u.username LIKE ? OR u.email LIKE ?) " +
                        "ORDER BY u.full_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String k = keyword != null ? "%" + keyword + "%" : "%";
            ps.setString(1, k); ps.setString(2, k); ps.setString(3, k);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("id",           rs.getInt("id"));
                row.put("username",     rs.getString("username"));
                row.put("fullName",     rs.getString("full_name"));
                row.put("email",        rs.getString("email") != null ? rs.getString("email") : "-");
                row.put("password",     rs.getString("password") != null ? rs.getString("password") : "-");
                row.put("createdAt",    rs.getTimestamp("created_at") != null
                        ? rs.getTimestamp("created_at").toString().substring(0, 10) : "-");
                row.put("activeBorrows", rs.getInt("active_borrows"));
                row.put("unpaidFine",   rs.getDouble("unpaid_fine"));
                list.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get active borrows with remaining days for a specific student
    public List<Map<String, Object>> getStudentActiveBorrows(int userId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql =
                "SELECT br.id, b.title, br.borrow_date, " +
                        "DATEDIFF(NOW(), br.borrow_date) AS days_kept, " +
                        "(14 - DATEDIFF(NOW(), br.borrow_date)) AS days_remaining, " +
                        "GREATEST(0, (DATEDIFF(NOW(), br.borrow_date) - 14) * 5) AS current_fine " +
                        "FROM borrow_records br " +
                        "JOIN books b ON br.book_id=b.id " +
                        "WHERE br.user_id=? AND br.return_date IS NULL " +
                        "ORDER BY br.borrow_date ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("title",        rs.getString("title"));
                row.put("borrowDate",   rs.getTimestamp("borrow_date") != null
                        ? rs.getTimestamp("borrow_date").toString().substring(0, 10) : "-");
                row.put("daysKept",     rs.getInt("days_kept"));
                row.put("daysRemaining", rs.getInt("days_remaining"));
                row.put("currentFine",  rs.getDouble("current_fine"));
                list.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean registerStudent(String username, String password,
                                   String fullName, String email) {
        String sql = "INSERT INTO users " +
                "(username,password,full_name,role,email) " +
                "VALUES (?,?,?,'student',?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username); ps.setString(2, password);
            ps.setString(3, fullName); ps.setString(4, email);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // ── Shared row mapper — ALL fields including password ──
    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));   // ← THE FIX
        u.setFullName(rs.getString("full_name"));
        u.setRole(rs.getString("role"));
        u.setEmail(rs.getString("email"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}