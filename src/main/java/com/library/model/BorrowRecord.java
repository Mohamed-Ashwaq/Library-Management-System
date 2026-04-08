package com.library.model;

import java.sql.Timestamp;

public class BorrowRecord {
    private int id;
    private int userId;
    private int bookId;
    private String bookTitle;
    private String username;
    private String fullName;
    private Timestamp borrowDate;
    private Timestamp returnDate;
    private double fineAmount;
    private boolean finePaid;

    public BorrowRecord() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getBookId() { return bookId; }
    public void setBookId(int bookId) { this.bookId = bookId; }

    public String getBookTitle() { return bookTitle; }
    public void setBookTitle(String bookTitle) { this.bookTitle = bookTitle; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public Timestamp getBorrowDate() { return borrowDate; }
    public void setBorrowDate(Timestamp borrowDate) { this.borrowDate = borrowDate; }

    public Timestamp getReturnDate() { return returnDate; }
    public void setReturnDate(Timestamp returnDate) { this.returnDate = returnDate; }

    public double getFineAmount() { return fineAmount; }
    public void setFineAmount(double fineAmount) { this.fineAmount = fineAmount; }

    public boolean isFinePaid() { return finePaid; }
    public void setFinePaid(boolean finePaid) { this.finePaid = finePaid; }

    // Helper — days borrowed
    public long getDaysBorrowed() {
        if (borrowDate == null) return 0;
        long end = returnDate != null ? returnDate.getTime() : System.currentTimeMillis();
        return (end - borrowDate.getTime()) / (1000 * 60 * 60 * 24);
    }

    // Helper — is overdue (more than 14 days)
    public boolean isOverdue() {
        return getDaysBorrowed() > 14 && returnDate == null;
    }
}