package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.BookRequestDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/student/dashboard")
public class StudentDashboardServlet extends HttpServlet {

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

        BookDAO bookDAO       = new BookDAO();
        BookRequestDAO reqDAO = new BookRequestDAO();

        // Active borrowed books (for the currently borrowed section)
        req.setAttribute("activeBooks",
                bookDAO.getActiveBorrowsWithDue(user.getId()));

        // Last 5 requests — shown in the new Request History section on dashboard
        req.setAttribute("myRequests",
                reqDAO.getStudentRequests(user.getId()));

        req.getRequestDispatcher("/student/dashboard.jsp").forward(req, resp);
    }
}
