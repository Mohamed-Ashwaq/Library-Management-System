package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.model.Book;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/student/searchBooks")
public class StudentSearchServlet extends HttpServlet {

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

        String keyword = req.getParameter("keyword");
        BookDAO bookDAO = new BookDAO();
        List<Book> books;

        if (keyword != null && !keyword.trim().isEmpty()) {
            books = bookDAO.searchBooks(keyword.trim());
            req.setAttribute("keyword", keyword.trim());
            req.setAttribute("searchPerformed", true);
        } else {
            books = bookDAO.getAllBooks();
            req.setAttribute("searchPerformed", false);
        }

        req.setAttribute("books", books);
        req.getRequestDispatcher("/student/searchBooks.jsp").forward(req, resp);
    }
}