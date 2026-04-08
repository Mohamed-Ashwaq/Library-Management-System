package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.model.Book;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/searchBook")
public class SearchBookServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Session check
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");

        // Only students can access this
        if (!"student".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            return;
        }

        String keyword = req.getParameter("keyword");
        BookDAO bookDAO = new BookDAO();
        List<Book> books;

        if (keyword != null && !keyword.trim().isEmpty()) {
            // Search by keyword
            books = bookDAO.searchBooks(keyword.trim());
            req.setAttribute("keyword", keyword.trim());
            req.setAttribute("searchPerformed", true);
        } else {
            // No keyword — load all books
            books = bookDAO.getAllBooks();
            req.setAttribute("searchPerformed", false);
        }

        req.setAttribute("books", books);
        req.getRequestDispatcher("/student/searchBooks.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // POST also supported — redirect to GET with keyword param
        String keyword = req.getParameter("keyword");
        if (keyword != null && !keyword.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/searchBook?keyword=" +
                    java.net.URLEncoder.encode(keyword.trim(), "UTF-8"));
        } else {
            resp.sendRedirect(req.getContextPath() + "/searchBook");
        }
    }
}