package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/borrowBook")
public class BorrowBookServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        int bookId = Integer.parseInt(req.getParameter("bookId"));

        BookDAO dao = new BookDAO();
        boolean success = dao.borrowBook(user.getId(), bookId);

        if (success) {
            req.setAttribute("message", "Book borrowed successfully!");
        } else {
            req.setAttribute("error", "Book is not available.");
        }
        req.setAttribute("books", dao.getAllBooks());
        req.getRequestDispatcher("/student/borrowBook.jsp").forward(req, resp);
    }
}