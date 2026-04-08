package com.library.model;

import java.sql.Timestamp;

public class BookRequest {
    private int id;
    private int userId;
    private int bookId;
    private String bookTitle;
    private String bookAuthor;
    private String bookGenre;
    private String username;
    private String fullName;
    private String status;
    private Timestamp requestDate;
    private Timestamp responseDate;
    private String adminNote;
    private int bookAvailable;
    private int activeBorrowCount;
    private double unpaidFine;
    private String requestType;
    private int borrowRecordId;

    // ── NEW: return-request due/fine info ──
    private long daysKept;        // how many days student has held the book
    private long daysRemaining;   // 14 - daysKept  (negative = overdue)
    private double currentFine;   // Rs. owed if overdue

    public BookRequest() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getBookId() { return bookId; }
    public void setBookId(int bookId) { this.bookId = bookId; }

    public String getBookTitle() { return bookTitle; }
    public void setBookTitle(String bookTitle) { this.bookTitle = bookTitle; }

    public String getBookAuthor() { return bookAuthor; }
    public void setBookAuthor(String bookAuthor) { this.bookAuthor = bookAuthor; }

    public String getBookGenre() { return bookGenre; }
    public void setBookGenre(String bookGenre) { this.bookGenre = bookGenre; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getRequestDate() { return requestDate; }
    public void setRequestDate(Timestamp requestDate) { this.requestDate = requestDate; }

    public Timestamp getResponseDate() { return responseDate; }
    public void setResponseDate(Timestamp responseDate) { this.responseDate = responseDate; }

    public String getAdminNote() { return adminNote; }
    public void setAdminNote(String adminNote) { this.adminNote = adminNote; }

    public int getBookAvailable() { return bookAvailable; }
    public void setBookAvailable(int bookAvailable) { this.bookAvailable = bookAvailable; }

    public int getActiveBorrowCount() { return activeBorrowCount; }
    public void setActiveBorrowCount(int activeBorrowCount) { this.activeBorrowCount = activeBorrowCount; }

    public double getUnpaidFine() { return unpaidFine; }
    public void setUnpaidFine(double unpaidFine) { this.unpaidFine = unpaidFine; }

    public String getRequestType() { return requestType; }
    public void setRequestType(String requestType) { this.requestType = requestType; }

    public int getBorrowRecordId() { return borrowRecordId; }
    public void setBorrowRecordId(int borrowRecordId) { this.borrowRecordId = borrowRecordId; }

    public long getDaysKept() { return daysKept; }
    public void setDaysKept(long daysKept) { this.daysKept = daysKept; }

    public long getDaysRemaining() { return daysRemaining; }
    public void setDaysRemaining(long daysRemaining) { this.daysRemaining = daysRemaining; }

    public double getCurrentFine() { return currentFine; }
    public void setCurrentFine(double currentFine) { this.currentFine = currentFine; }

    public boolean isOverdue() { return daysKept > 14; }

    public boolean isEligible() {
        return activeBorrowCount < 3 && unpaidFine <= 0 && bookAvailable > 0;
    }

    public String getIneligibleReason() {
        if (unpaidFine > 0) return "Unpaid fine of Rs." + String.format("%.0f", unpaidFine);
        if (activeBorrowCount >= 3) return "Borrow limit reached (3/3)";
        if (bookAvailable <= 0) return "Book not available";
        return "";
    }
}