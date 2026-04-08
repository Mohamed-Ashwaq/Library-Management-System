package com.library.servlet;

import com.library.dao.LogDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute("user");
            if (user != null && "student".equals(user.getRole())) {
                // Mark exit time when student clicks Get Back
                LogDAO logDAO = new LogDAO();
                logDAO.markExit(user.getId());
                System.out.println("Exit marked for: " + user.getUsername());
            }
            session.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/login");
    }
}