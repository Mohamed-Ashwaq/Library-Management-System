package com.library.servlet;

import com.library.dao.BookRequestDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/bookRequests")
public class AdminBookRequestServlet extends HttpServlet {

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
        loadPage(req, resp);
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

        String action    = req.getParameter("action");
        int requestId    = Integer.parseInt(req.getParameter("requestId"));
        String adminNote = req.getParameter("adminNote");

        BookRequestDAO dao = new BookRequestDAO();

        if ("accept".equals(action)) {
            String result = dao.acceptRequest(requestId);

            if (result.startsWith("BORROW_ACCEPTED")) {
                req.setAttribute("message",
                        "✅ Borrow request accepted! Book has been issued to the student.");

            } else if (result.startsWith("RETURN_ACCEPTED")) {
                // Format: RETURN_ACCEPTED:days
                String days = result.contains(":") ? result.split(":")[1] : "?";
                req.setAttribute("message",
                        "✅ Return accepted! Book returned on time (" + days +
                                " days kept, no fine). Book stock restored.");

            } else if (result.startsWith("RETURN_OVERDUE")) {
                // Format: RETURN_OVERDUE:days:fine
                String[] parts = result.split(":");
                String days = parts.length > 1 ? parts[1] : "?";
                String fine = parts.length > 2 ? parts[2] : "?";
                req.setAttribute("error",
                        "❌ Return declined — Book overdue! Kept for " + days +
                                " days (limit: 14 days). Fine of Rs." + fine +
                                " is pending. Student has been notified.");

            } else {
                req.setAttribute("error",
                        "❌ Failed to process. Record may no longer be valid.");
            }

        } else if ("decline".equals(action)) {
            boolean success = dao.declineRequest(requestId, adminNote);
            if (success) {
                req.setAttribute("message", "Request declined successfully.");
            } else {
                req.setAttribute("error", "Failed to decline request.");
            }
        }

        loadPage(req, resp);
    }

    private void loadPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        BookRequestDAO dao = new BookRequestDAO();
        req.setAttribute("requests", dao.getAllRequests());
        req.setAttribute("pendingCount", dao.getPendingCount());
        req.getRequestDispatcher("/admin/bookRequests.jsp").forward(req, resp);
    }
}