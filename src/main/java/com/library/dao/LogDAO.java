package com.library.dao;

import java.sql.*;
import java.util.*;

public class LogDAO {

    public void markEntry(int userId, String username, String fullName) {
        String sql = "INSERT INTO entry_exit_log " +
                "(user_id, username, full_name, entry_time) " +
                "VALUES (?, ?, ?, NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, username);
            ps.setString(3, fullName);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void markExit(int userId) {
        String sql = "UPDATE entry_exit_log SET exit_time = NOW() " +
                "WHERE user_id = ? AND exit_time IS NULL " +
                "ORDER BY entry_time DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Map<String, String>> getAllLogs() {
        List<Map<String, String>> logs = new ArrayList<>();
        String sql = "SELECT *, " +
                "TIMESTAMPDIFF(MINUTE, entry_time, " +
                "  COALESCE(exit_time, NOW())) AS duration_min " +
                "FROM entry_exit_log " +
                "ORDER BY entry_time DESC LIMIT 40";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("id",       String.valueOf(rs.getInt("id")));
                row.put("username", rs.getString("username"));
                row.put("fullName", rs.getString("full_name"));

                Timestamp entry = rs.getTimestamp("entry_time");
                row.put("entryTime", entry != null
                        ? entry.toString().substring(0, 16).replace("T", " ") : "—");

                Timestamp exit = rs.getTimestamp("exit_time");
                row.put("exitTime", exit != null
                        ? exit.toString().substring(0, 16).replace("T", " ") : null);

                int mins = rs.getInt("duration_min");
                if (exit == null) {
                    row.put("duration", null);
                } else if (mins < 60) {
                    row.put("duration", mins + " min");
                } else {
                    int h = mins / 60;
                    int m = mins % 60;
                    row.put("duration", h + "h " + (m > 0 ? m + "m" : ""));
                }

                row.put("stillInside", exit == null ? "true" : "false");
                logs.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return logs;
    }

    // ── NEW METHOD — fetches the single most recent log for one student ──
    public Map<String, String> getLastLog(int userId) {
        String sql = "SELECT *, " +
                "TIMESTAMPDIFF(MINUTE, entry_time, " +
                "  COALESCE(exit_time, NOW())) AS duration_min " +
                "FROM entry_exit_log " +
                "WHERE user_id = ? " +
                "ORDER BY entry_time DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, String> row = new LinkedHashMap<>();
                    row.put("id",       String.valueOf(rs.getInt("id")));
                    row.put("username", rs.getString("username"));
                    row.put("fullName", rs.getString("full_name"));

                    Timestamp entry = rs.getTimestamp("entry_time");
                    row.put("entryTime", entry != null
                            ? entry.toString().substring(0, 16).replace("T", " ") : "—");

                    Timestamp exit = rs.getTimestamp("exit_time");
                    row.put("exitTime", exit != null
                            ? exit.toString().substring(0, 16).replace("T", " ") : null);

                    int mins = rs.getInt("duration_min");
                    if (exit == null) {
                        row.put("duration", null);
                    } else if (mins < 60) {
                        row.put("duration", mins + " min");
                    } else {
                        int h = mins / 60;
                        int m = mins % 60;
                        row.put("duration", h + "h " + (m > 0 ? m + "m" : ""));
                    }

                    row.put("stillInside", exit == null ? "true" : "false");
                    return row;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null; // no log found for this user
    }
}