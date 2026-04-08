package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/registerMember")
public class AdminRegisterMemberServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }

        // Load all students to show list
        UserDAO userDAO = new UserDAO();
        req.setAttribute("members", userDAO.getAllStudents());
        req.getRequestDispatcher("/admin/registerMember.jsp")
                .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String fullName = req.getParameter("fullName");
        String email    = req.getParameter("email");

        // Validation
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                fullName == null || fullName.trim().isEmpty()) {
            req.setAttribute("error",
                    "Full name, username and password are required.");
        } else {
            UserDAO userDAO = new UserDAO();
            boolean success = userDAO.registerStudent(
                    username.trim(), password.trim(),
                    fullName.trim(),
                    email != null ? email.trim() : ""
            );
            if (success) {
                req.setAttribute("message",
                        "✅ Member '" + fullName.trim() +
                                "' registered successfully! They can now login.");
            } else {
                req.setAttribute("error",
                        "❌ Username already exists. Please choose another.");
            }
        }

        UserDAO userDAO = new UserDAO();
        req.setAttribute("members", userDAO.getAllStudents());
        req.getRequestDispatcher("/admin/registerMember.jsp")
                .forward(req, resp);
    }
}