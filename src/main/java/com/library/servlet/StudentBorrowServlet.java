package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.model.Book;
import com.library.model.BorrowRecord;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/student/borrowBook")
public class StudentBorrowServlet extends HttpServlet {

    private static final int MAX_BORROW_LIMIT = 3;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"student".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        loadPage(req, resp, user);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"student".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        BookDAO bookDAO = new BookDAO();
        int bookId = Integer.parseInt(req.getParameter("bookId"));

        // Check 1 — unpaid fines
        boolean hasFines = bookDAO.hasUnpaidFines(user.getId());
        if (hasFines) {
            double totalFine = bookDAO.getTotalUnpaidFine(user.getId());
            req.setAttribute("blockError",
                    "FINE_PENDING:" + String.format("%.0f", totalFine));
            loadPage(req, resp, user);
            return;
        }

        // Check 2 — borrow limit
        int activeBorrows = bookDAO.getActiveBorrowCount(user.getId());
        if (activeBorrows >= MAX_BORROW_LIMIT) {
            req.setAttribute("blockError", "LIMIT_EXCEEDED");
            loadPage(req, resp, user);
            return;
        }

        // All checks passed — borrow the book
        boolean success = bookDAO.borrowBook(user.getId(), bookId);
        if (success) {
            int remaining = MAX_BORROW_LIMIT - (activeBorrows + 1);
            req.setAttribute("message",
                    "SUCCESS:" + remaining);
        } else {
            req.setAttribute("error", "Book is not available.");
        }

        loadPage(req, resp, user);
    }

    private void loadPage(HttpServletRequest req,
                          HttpServletResponse resp, User user)
            throws ServletException, IOException {
        BookDAO bookDAO = new BookDAO();
        req.setAttribute("books", bookDAO.getAllBooks());
        req.setAttribute("activeBorrowCount",
                bookDAO.getActiveBorrowCount(user.getId()));
        req.setAttribute("activeBorrows",
                bookDAO.getActiveBorrowsWithDue(user.getId()));
        req.setAttribute("hasUnpaidFines",
                bookDAO.hasUnpaidFines(user.getId()));
        req.setAttribute("totalUnpaidFine",
                bookDAO.getTotalUnpaidFine(user.getId()));
        req.getRequestDispatcher("/student/borrowBook.jsp").forward(req, resp);
    }
}