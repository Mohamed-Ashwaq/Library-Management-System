package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/student/register")
public class StudentRegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // If student is already logged in → redirect to dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            if ("student".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/student/dashboard");
                return;
            }
        }

        req.getRequestDispatcher("/student/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String fullName = req.getParameter("fullName");
        String email    = req.getParameter("email");

        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                fullName == null || fullName.trim().isEmpty()) {
            req.setAttribute("error", "Full name, username and password are required.");
            req.getRequestDispatcher("/student/register.jsp").forward(req, resp);
            return;
        }

        UserDAO userDAO = new UserDAO();
        boolean success = userDAO.registerStudent(
                username.trim(),
                password.trim(),
                fullName.trim(),
                email != null ? email.trim() : ""
        );

        if (success) {
            req.setAttribute("success", "Registration successful! Member can now login.");
        } else {
            req.setAttribute("error", "Username already exists. Please choose another.");
        }

        req.getRequestDispatcher("/student/register.jsp").forward(req, resp);
    }
}
