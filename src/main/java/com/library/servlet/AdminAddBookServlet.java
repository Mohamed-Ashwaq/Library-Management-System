package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/addBook")
public class AdminAddBookServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        BookDAO bookDAO = new BookDAO();
        req.setAttribute("books", bookDAO.getAllBooks());
        req.getRequestDispatcher("/admin/addBook.jsp").forward(req, resp);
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
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        BookDAO bookDAO = new BookDAO();

        if ("add".equals(action)) {
            String title    = req.getParameter("title");
            String author   = req.getParameter("author");
            String genre    = req.getParameter("genre");
            String qtyStr   = req.getParameter("quantity");

            // Validation
            if (title == null || title.trim().isEmpty() ||
                    author == null || author.trim().isEmpty() ||
                    genre == null || genre.trim().isEmpty() ||
                    qtyStr == null || qtyStr.trim().isEmpty()) {
                req.setAttribute("error", "All fields are required.");
            } else {
                try {
                    int quantity = Integer.parseInt(qtyStr.trim());
                    if (quantity < 1) {
                        req.setAttribute("error", "Quantity must be at least 1.");
                    } else {
                        boolean success = bookDAO.addBook(
                                title.trim(), author.trim(),
                                genre.trim(), quantity
                        );
                        if (success) {
                            req.setAttribute("message",
                                    "✅ Book '" + title.trim() + "' added successfully!");
                        } else {
                            req.setAttribute("error", "❌ Failed to add book.");
                        }
                    }
                } catch (NumberFormatException e) {
                    req.setAttribute("error", "Quantity must be a valid number.");
                }
            }

        } else if ("delete".equals(action)) {
            int bookId = Integer.parseInt(req.getParameter("bookId"));
            boolean success = bookDAO.deleteBook(bookId);
            if (success) {
                req.setAttribute("message", "✅ Book deleted successfully!");
            } else {
                req.setAttribute("error",
                        "❌ Cannot delete — book may have active borrows.");
            }
        }

        req.setAttribute("books", bookDAO.getAllBooks());
        req.getRequestDispatcher("/admin/addBook.jsp").forward(req, resp);
    }
}