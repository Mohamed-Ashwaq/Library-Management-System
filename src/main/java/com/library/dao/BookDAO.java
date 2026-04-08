package com.library.dao;

import com.library.model.Book;
import com.library.model.BorrowRecord;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookDAO {

    public List<Book> getAllBooks() {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books ORDER BY title";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapBook(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Book> searchBooks(String keyword) {
        List<Book> list = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE title LIKE ? OR author LIKE ? OR genre LIKE ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String k = "%" + keyword + "%";
            ps.setString(1, k);
            ps.setString(2, k);
            ps.setString(3, k);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapBook(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean borrowBook(int userId, int bookId) {
        String check       = "SELECT available FROM books WHERE id = ?";
        String insertBorrow = "INSERT INTO borrow_records (user_id, book_id) VALUES (?, ?)";
        String updateBook  = "UPDATE books SET available = available - 1 WHERE id = ? AND available > 0";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            PreparedStatement ps1 = conn.prepareStatement(check);
            ps1.setInt(1, bookId);
            ResultSet rs = ps1.executeQuery();
            if (rs.next() && rs.getInt("available") > 0) {
                PreparedStatement ps2 = conn.prepareStatement(insertBorrow);
                ps2.setInt(1, userId);
                ps2.setInt(2, bookId);
                ps2.executeUpdate();

                PreparedStatement ps3 = conn.prepareStatement(updateBook);
                ps3.setInt(1, bookId);
                ps3.executeUpdate();

                conn.commit();
                return true;
            }
            conn.rollback();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<BorrowRecord> getBorrowHistory(int userId) {
        List<BorrowRecord> list = new ArrayList<>();
        String sql = "SELECT br.*, b.title FROM borrow_records br " +
                "JOIN books b ON br.book_id = b.id " +
                "WHERE br.user_id = ? ORDER BY br.borrow_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                BorrowRecord rec = new BorrowRecord();
                rec.setId(rs.getInt("id"));
                rec.setBookId(rs.getInt("book_id"));
                rec.setBookTitle(rs.getString("title"));
                rec.setBorrowDate(rs.getTimestamp("borrow_date"));
                rec.setReturnDate(rs.getTimestamp("return_date"));
                rec.setFineAmount(rs.getDouble("fine_amount"));
                rec.setFinePaid(rs.getBoolean("fine_paid"));
                list.add(rec);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<BorrowRecord> getAllActiveBorrows() {
        List<BorrowRecord> list = new ArrayList<>();
        String sql = "SELECT br.*, b.title, u.username, u.full_name " +
                "FROM borrow_records br " +
                "JOIN books b ON br.book_id = b.id " +
                "JOIN users u ON br.user_id = u.id " +
                "WHERE br.return_date IS NULL " +
                "ORDER BY br.borrow_date ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapBorrowRecord(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<BorrowRecord> getAllBorrowHistory() {
        List<BorrowRecord> list = new ArrayList<>();
        String sql = "SELECT br.*, b.title, u.username, u.full_name " +
                "FROM borrow_records br " +
                "JOIN books b ON br.book_id = b.id " +
                "JOIN users u ON br.user_id = u.id " +
                "ORDER BY br.borrow_date DESC LIMIT 100";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapBorrowRecord(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean returnBook(int borrowId) {
        String getRecord   = "SELECT * FROM borrow_records WHERE id = ?";
        String updateReturn = "UPDATE borrow_records SET return_date = NOW(), fine_amount = ? WHERE id = ?";
        String updateBook  = "UPDATE books SET available = available + 1 WHERE id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            PreparedStatement ps1 = conn.prepareStatement(getRecord);
            ps1.setInt(1, borrowId);
            ResultSet rs = ps1.executeQuery();

            if (rs.next()) {
                Timestamp borrowDate = rs.getTimestamp("borrow_date");
                int bookId = rs.getInt("book_id");

                // Calculate fine — Rs.5 per day after 14 days
                long daysKept = (System.currentTimeMillis() - borrowDate.getTime())
                        / (1000 * 60 * 60 * 24);
                double fine = 0.0;
                if (daysKept > 14) {
                    fine = (daysKept - 14) * 5.0;
                }

                PreparedStatement ps2 = conn.prepareStatement(updateReturn);
                ps2.setDouble(1, fine);
                ps2.setInt(2, borrowId);
                ps2.executeUpdate();

                PreparedStatement ps3 = conn.prepareStatement(updateBook);
                ps3.setInt(1, bookId);
                ps3.executeUpdate();

                conn.commit();
                return true;
            }
            conn.rollback();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean markFinePaid(int borrowId) {
        String sql = "UPDATE borrow_records SET fine_paid = TRUE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, borrowId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Book mapBook(ResultSet rs) throws SQLException {
        Book b = new Book();
        b.setId(rs.getInt("id"));
        b.setTitle(rs.getString("title"));
        b.setAuthor(rs.getString("author"));
        b.setGenre(rs.getString("genre"));
        b.setQuantity(rs.getInt("quantity"));
        b.setAvailable(rs.getInt("available"));
        return b;
    }

    private BorrowRecord mapBorrowRecord(ResultSet rs) throws SQLException {
        BorrowRecord rec = new BorrowRecord();
        rec.setId(rs.getInt("id"));
        rec.setUserId(rs.getInt("user_id"));
        rec.setBookId(rs.getInt("book_id"));
        rec.setBookTitle(rs.getString("title"));
        rec.setUsername(rs.getString("username"));
        rec.setFullName(rs.getString("full_name"));
        rec.setBorrowDate(rs.getTimestamp("borrow_date"));
        rec.setReturnDate(rs.getTimestamp("return_date"));
        rec.setFineAmount(rs.getDouble("fine_amount"));
        rec.setFinePaid(rs.getBoolean("fine_paid"));
        return rec;
    }
    public boolean addBook(String title, String author, String genre, int quantity) {
        String sql = "INSERT INTO books (title, author, genre, quantity, available) " +
                "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, genre);
            ps.setInt(4, quantity);
            ps.setInt(5, quantity); // available = quantity when first added
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteBook(int bookId) {
        // Only delete if no active borrows exist for this book
        String checkBorrow = "SELECT COUNT(*) FROM borrow_records " +
                "WHERE book_id = ? AND return_date IS NULL";
        String deleteSql   = "DELETE FROM books WHERE id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            // Check active borrows first
            PreparedStatement ps1 = conn.prepareStatement(checkBorrow);
            ps1.setInt(1, bookId);
            ResultSet rs = ps1.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                // Has active borrows — cannot delete
                return false;
            }
            // Safe to delete
            PreparedStatement ps2 = conn.prepareStatement(deleteSql);
            ps2.setInt(1, bookId);
            return ps2.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    // Get active borrow count for a student
    public int getActiveBorrowCount(int userId) {
        String sql = "SELECT COUNT(*) FROM borrow_records " +
                "WHERE user_id = ? AND return_date IS NULL";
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

    // Check if student has unpaid fines
    public boolean hasUnpaidFines(int userId) {
        String sql = "SELECT COUNT(*) FROM borrow_records " +
                "WHERE user_id = ? AND fine_amount > 0 " +
                "AND fine_paid = FALSE AND return_date IS NOT NULL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Get total unpaid fine amount for a student
    public double getTotalUnpaidFine(int userId) {
        String sql = "SELECT SUM(fine_amount) FROM borrow_records " +
                "WHERE user_id = ? AND fine_amount > 0 " +
                "AND fine_paid = FALSE AND return_date IS NOT NULL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Get active borrows with due date info for a student
    public List<BorrowRecord> getActiveBorrowsWithDue(int userId) {
        List<BorrowRecord> list = new ArrayList<>();
        String sql = "SELECT br.*, b.title FROM borrow_records br " +
                "JOIN books b ON br.book_id = b.id " +
                "WHERE br.user_id = ? AND br.return_date IS NULL " +
                "ORDER BY br.borrow_date ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                BorrowRecord rec = new BorrowRecord();
                rec.setId(rs.getInt("id"));
                rec.setBookId(rs.getInt("book_id"));
                rec.setBookTitle(rs.getString("title"));
                rec.setBorrowDate(rs.getTimestamp("borrow_date"));
                rec.setFineAmount(rs.getDouble("fine_amount"));
                rec.setFinePaid(rs.getBoolean("fine_paid"));
                list.add(rec);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}