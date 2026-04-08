package com.library.dao;

import com.library.model.BookRequest;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class BookRequestDAO {

    // Student sends a BORROW request
    public String sendRequest(int userId, int bookId) {
        String checkPending  = "SELECT id FROM book_requests " +
                "WHERE user_id=? AND book_id=? AND status='pending' AND request_type='borrow'";
        String checkBorrowed = "SELECT id FROM borrow_records " +
                "WHERE user_id=? AND book_id=? AND return_date IS NULL";
        String insert = "INSERT INTO book_requests (user_id, book_id, request_type) VALUES (?,?,'borrow')";

        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement ps1 = conn.prepareStatement(checkPending);
            ps1.setInt(1, userId); ps1.setInt(2, bookId);
            if (ps1.executeQuery().next()) return "ALREADY_REQUESTED";

            PreparedStatement ps2 = conn.prepareStatement(checkBorrowed);
            ps2.setInt(1, userId); ps2.setInt(2, bookId);
            if (ps2.executeQuery().next()) return "ALREADY_BORROWED";

            PreparedStatement ps3 = conn.prepareStatement(insert);
            ps3.setInt(1, userId); ps3.setInt(2, bookId);
            ps3.executeUpdate();
            return "SUCCESS";
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "ERROR";
    }

    // Student sends a RETURN request for an active borrow
    public String sendReturnRequest(int userId, int borrowRecordId) {
        String checkBorrow  = "SELECT br.id, br.book_id FROM borrow_records br " +
                "WHERE br.id=? AND br.user_id=? AND br.return_date IS NULL";
        String checkPending = "SELECT id FROM book_requests " +
                "WHERE user_id=? AND borrow_record_id=? AND status='pending' AND request_type='return'";
        String insert = "INSERT INTO book_requests (user_id, book_id, request_type, borrow_record_id) " +
                "VALUES (?,?,'return',?)";

        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement ps1 = conn.prepareStatement(checkBorrow);
            ps1.setInt(1, borrowRecordId); ps1.setInt(2, userId);
            ResultSet rs = ps1.executeQuery();
            if (!rs.next()) return "NOT_FOUND";
            int bookId = rs.getInt("book_id");

            PreparedStatement ps2 = conn.prepareStatement(checkPending);
            ps2.setInt(1, userId); ps2.setInt(2, borrowRecordId);
            if (ps2.executeQuery().next()) return "ALREADY_REQUESTED";

            PreparedStatement ps3 = conn.prepareStatement(insert);
            ps3.setInt(1, userId); ps3.setInt(2, bookId); ps3.setInt(3, borrowRecordId);
            ps3.executeUpdate();
            return "SUCCESS";
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "ERROR";
    }

    // Get all requests for admin — includes due/fine info for return requests
    public List<BookRequest> getAllRequests() {
        List<BookRequest> list = new ArrayList<>();
        String sql =
                "SELECT br.*, b.title, b.author, b.genre, b.available, " +
                        "u.username, u.full_name, " +
                        "(SELECT COUNT(*) FROM borrow_records bor " +
                        "  WHERE bor.user_id=br.user_id AND bor.return_date IS NULL) AS active_count, " +
                        "(SELECT COALESCE(SUM(fine_amount),0) FROM borrow_records fin " +
                        "  WHERE fin.user_id=br.user_id AND fin.fine_paid=FALSE " +
                        "  AND fin.return_date IS NOT NULL) AS unpaid_fine, " +
                        // For return requests: pull borrow_date from the linked borrow_record
                        "borrow_rec.borrow_date AS linked_borrow_date " +
                        "FROM book_requests br " +
                        "JOIN books b ON br.book_id=b.id " +
                        "JOIN users u ON br.user_id=u.id " +
                        "LEFT JOIN borrow_records borrow_rec ON borrow_rec.id=br.borrow_record_id " +
                        "ORDER BY br.request_date DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRequest(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get pending requests count for notification badge
    public int getPendingCount() {
        String sql = "SELECT COUNT(*) FROM book_requests WHERE status='pending'";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Get requests by student
    public List<BookRequest> getStudentRequests(int userId) {
        List<BookRequest> list = new ArrayList<>();
        String sql =
                "SELECT br.*, b.title, b.author, b.genre, b.available, " +
                        "u.username, u.full_name, 0 AS active_count, 0 AS unpaid_fine, " +
                        "NULL AS linked_borrow_date " +
                        "FROM book_requests br " +
                        "JOIN books b ON br.book_id=b.id " +
                        "JOIN users u ON br.user_id=u.id " +
                        "WHERE br.user_id=? ORDER BY br.request_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRequest(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Get active borrows eligible for a return request
    public List<com.library.model.BorrowRecord> getBorrowsEligibleForReturn(int userId) {
        List<com.library.model.BorrowRecord> list = new ArrayList<>();
        String sql = "SELECT bor.*, b.title FROM borrow_records bor " +
                "JOIN books b ON bor.book_id=b.id " +
                "WHERE bor.user_id=? AND bor.return_date IS NULL " +
                "AND EXISTS (SELECT 1 FROM book_requests req " +
                "  WHERE req.user_id=bor.user_id AND req.book_id=bor.book_id " +
                "  AND req.status='accepted' AND req.request_type='borrow') " +
                "AND NOT EXISTS (SELECT 1 FROM book_requests ret " +
                "  WHERE ret.borrow_record_id=bor.id AND ret.status='pending' " +
                "  AND ret.request_type='return') " +
                "ORDER BY bor.borrow_date ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                com.library.model.BorrowRecord rec = new com.library.model.BorrowRecord();
                rec.setId(rs.getInt("id"));
                rec.setBookId(rs.getInt("book_id"));
                rec.setBookTitle(rs.getString("title"));
                rec.setBorrowDate(rs.getTimestamp("borrow_date"));
                list.add(rec);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Borrow record ids that already have a pending RETURN request by this student
    public Set<Integer> getPendingReturnBorrowRecordIds(int userId) {
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT borrow_record_id FROM book_requests " +
                "WHERE user_id=? AND status='pending' AND request_type='return' " +
                "AND borrow_record_id IS NOT NULL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) ids.add(rs.getInt("borrow_record_id"));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }

    /**
     * Admin accepts a request.
     * BORROW  → issues book                        → "BORROW_ACCEPTED"
     * RETURN on time → processes return             → "RETURN_ACCEPTED:days"
     * RETURN overdue → declines, sets admin_note    → "RETURN_OVERDUE:days:fine"
     */
    public String acceptRequest(int requestId) {
        String getReq        = "SELECT * FROM book_requests WHERE id=?";
        String updateAccept  = "UPDATE book_requests SET status='accepted', response_date=NOW() WHERE id=?";
        String updateDecline = "UPDATE book_requests SET status='declined', response_date=NOW(), admin_note=? WHERE id=?";
        String insertBorrow  = "INSERT INTO borrow_records (user_id, book_id) VALUES (?,?)";
        String updateBook    = "UPDATE books SET available=available-1 WHERE id=? AND available>0";
        String doReturn      = "UPDATE borrow_records SET return_date=NOW(), fine_amount=0 WHERE id=?";
        String restoreBook   = "UPDATE books SET available=available+1 WHERE id=?";
        String getBorrow     = "SELECT * FROM borrow_records WHERE id=?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            PreparedStatement ps1 = conn.prepareStatement(getReq);
            ps1.setInt(1, requestId);
            ResultSet rs = ps1.executeQuery();
            if (!rs.next()) { conn.rollback(); return "NOT_FOUND"; }

            int    userId      = rs.getInt("user_id");
            int    bookId      = rs.getInt("book_id");
            String reqType     = rs.getString("request_type");
            int    borrowRecId = rs.getInt("borrow_record_id");

            if ("borrow".equals(reqType)) {
                PreparedStatement ps2 = conn.prepareStatement(updateAccept);
                ps2.setInt(1, requestId); ps2.executeUpdate();

                PreparedStatement ps3 = conn.prepareStatement(insertBorrow);
                ps3.setInt(1, userId); ps3.setInt(2, bookId); ps3.executeUpdate();

                PreparedStatement ps4 = conn.prepareStatement(updateBook);
                ps4.setInt(1, bookId); ps4.executeUpdate();

                conn.commit();
                return "BORROW_ACCEPTED";

            } else {
                PreparedStatement ps2 = conn.prepareStatement(getBorrow);
                ps2.setInt(1, borrowRecId);
                ResultSet brs = ps2.executeQuery();
                if (!brs.next()) { conn.rollback(); return "BORROW_NOT_FOUND"; }

                Timestamp borrowDate = brs.getTimestamp("borrow_date");
                long daysKept = (System.currentTimeMillis() - borrowDate.getTime())
                        / (1000L * 60 * 60 * 24);

                if (daysKept > 14) {
                    double fine = (daysKept - 14) * 5.0;
                    long overdueDays = daysKept - 14;
                    String note = "⚠️ Return request declined — book is overdue.\n" +
                            "📅 Borrowed: " + borrowDate.toString().substring(0, 10) + "\n" +
                            "📆 Days kept: " + daysKept + " days (limit: 14 days)\n" +
                            "🔴 Overdue by: " + overdueDays + " day(s)\n" +
                            "💰 Fine due: Rs." + String.format("%.0f", fine) +
                            " (Rs.5 × " + overdueDays + " overdue days)\n" +
                            "Please clear your fine at the library counter before returning.";

                    PreparedStatement ps3 = conn.prepareStatement(updateDecline);
                    ps3.setString(1, note);
                    ps3.setInt(2, requestId);
                    ps3.executeUpdate();

                    conn.commit();
                    return "RETURN_OVERDUE:" + daysKept + ":" + String.format("%.0f", fine);

                } else {
                    PreparedStatement ps3 = conn.prepareStatement(updateAccept);
                    ps3.setInt(1, requestId); ps3.executeUpdate();

                    PreparedStatement ps4 = conn.prepareStatement(doReturn);
                    ps4.setInt(1, borrowRecId); ps4.executeUpdate();

                    PreparedStatement ps5 = conn.prepareStatement(restoreBook);
                    ps5.setInt(1, bookId); ps5.executeUpdate();

                    conn.commit();
                    return "RETURN_ACCEPTED:" + daysKept;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "ERROR";
    }

    // Admin manually declines a request — note is shown to the student
    public boolean declineRequest(int requestId, String note) {
        String sql = "UPDATE book_requests SET status='declined', " +
                "response_date=NOW(), admin_note=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, note != null && !note.trim().isEmpty()
                    ? note : "Request declined by admin.");
            ps.setInt(2, requestId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Get pending request count for a specific student
    public int getStudentPendingCount(int userId) {
        String sql = "SELECT COUNT(*) FROM book_requests WHERE user_id=? AND status='pending'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private BookRequest mapRequest(ResultSet rs) throws SQLException {
        BookRequest req = new BookRequest();
        req.setId(rs.getInt("id"));
        req.setUserId(rs.getInt("user_id"));
        req.setBookId(rs.getInt("book_id"));
        req.setBookTitle(rs.getString("title"));
        req.setBookAuthor(rs.getString("author"));
        req.setBookGenre(rs.getString("genre"));
        req.setBookAvailable(rs.getInt("available"));
        req.setUsername(rs.getString("username"));
        req.setFullName(rs.getString("full_name"));
        req.setStatus(rs.getString("status"));
        req.setRequestDate(rs.getTimestamp("request_date"));
        req.setResponseDate(rs.getTimestamp("response_date"));
        req.setAdminNote(rs.getString("admin_note"));
        req.setActiveBorrowCount(rs.getInt("active_count"));
        req.setUnpaidFine(rs.getDouble("unpaid_fine"));
        String requestType = rs.getString("request_type");
        req.setRequestType(requestType != null ? requestType : "borrow");
        try { req.setBorrowRecordId(rs.getInt("borrow_record_id")); }
        catch (SQLException ignored) {}

        // ── Compute due/fine info for return requests ──
        try {
            Timestamp linkedBorrowDate = rs.getTimestamp("linked_borrow_date");
            if (linkedBorrowDate != null) {
                long daysKept = (System.currentTimeMillis() - linkedBorrowDate.getTime())
                        / (1000L * 60 * 60 * 24);
                req.setDaysKept(daysKept);
                req.setDaysRemaining(14 - daysKept);
                req.setCurrentFine(daysKept > 14 ? (daysKept - 14) * 5.0 : 0);
            }
        } catch (SQLException ignored) {}

        return req;
    }
}
