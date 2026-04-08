package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.BookRequestDAO;
import com.library.dao.LogDAO;
import com.library.dao.UserDAO;
import com.library.model.BorrowRecord;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User admin = (User) session.getAttribute("user");
        if (!"admin".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }

        BookRequestDAO dao = new BookRequestDAO();
        req.setAttribute("pendingCount", dao.getPendingCount());

        // Search by query
        String q = req.getParameter("q");
        if (q != null && !q.trim().isEmpty()) {
            UserDAO userDAO = new UserDAO();
            req.setAttribute("searchResults", userDAO.searchStudents(q.trim()));
            req.setAttribute("searchQuery", q.trim());
        }

        // Load member detail
        String memberIdStr = req.getParameter("memberId");
        if (memberIdStr != null && !memberIdStr.trim().isEmpty()) {
            try {
                int memberId = Integer.parseInt(memberIdStr.trim());
                loadMemberDetail(req, memberId);
                if (q != null) req.setAttribute("searchQuery", q.trim());
            } catch (NumberFormatException ignored) {}
        }

        req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User admin = (User) session.getAttribute("user");
        if (!"admin".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }

        String action       = req.getParameter("action");
        String requestIdStr = req.getParameter("requestId");
        String memberIdStr  = req.getParameter("memberId");
        String adminNote    = req.getParameter("adminNote");
        String q            = req.getParameter("q");

        BookRequestDAO reqDAO = new BookRequestDAO();

        if (requestIdStr != null && !requestIdStr.trim().isEmpty()) {
            int requestId = Integer.parseInt(requestIdStr.trim());

            if ("accept".equals(action)) {
                String result = reqDAO.acceptRequest(requestId);
                if (result.startsWith("BORROW_ACCEPTED")) {
                    req.getSession().setAttribute("flashMsg", "✅ Borrow request accepted! Book issued.");
                } else if (result.startsWith("RETURN_ACCEPTED")) {
                    String days = result.contains(":") ? result.split(":")[1] : "?";
                    req.getSession().setAttribute("flashMsg",
                            "✅ Return accepted! Returned on time (" + days + " days, no fine).");
                } else if (result.startsWith("RETURN_OVERDUE")) {
                    String[] parts = result.split(":");
                    String days = parts.length > 1 ? parts[1] : "?";
                    String fine = parts.length > 2 ? parts[2] : "?";
                    req.getSession().setAttribute("flashErr",
                            "❌ Return declined — Overdue! " + days +
                                    " days kept. Fine: Rs." + fine + ". Student notified.");
                } else {
                    req.getSession().setAttribute("flashErr", "❌ Failed to process request.");
                }
            } else if ("decline".equals(action)) {
                boolean ok = reqDAO.declineRequest(requestId,
                        adminNote != null ? adminNote : "Declined by admin.");
                if (ok) req.getSession().setAttribute("flashMsg", "Request declined.");
                else    req.getSession().setAttribute("flashErr", "Failed to decline.");
            }
        }

        String redirect = req.getContextPath() + "/admin/dashboard";
        String sep = "?";
        if (memberIdStr != null && !memberIdStr.isEmpty()) {
            redirect += sep + "memberId=" + memberIdStr; sep = "&";
        }
        if (q != null && !q.isEmpty()) {
            redirect += sep + "q=" + java.net.URLEncoder.encode(q, "UTF-8");
        }
        resp.sendRedirect(redirect);
    }

    private void loadMemberDetail(HttpServletRequest req, int memberId) {
        UserDAO userDAO       = new UserDAO();
        BookDAO bookDAO       = new BookDAO();
        BookRequestDAO reqDAO = new BookRequestDAO();
        LogDAO logDAO         = new LogDAO();

        User member = userDAO.getStudentById(memberId);
        if (member != null) {
            req.setAttribute("member",            member);
            req.setAttribute("lastLog",           logDAO.getLastLog(memberId));
            req.setAttribute("activeBorrowCount", bookDAO.getActiveBorrowCount(memberId));
            req.setAttribute("hasUnpaidFines",    bookDAO.hasUnpaidFines(memberId));
            req.setAttribute("totalUnpaidFine",   bookDAO.getTotalUnpaidFine(memberId));
            req.setAttribute("memberId",          memberId);
            req.setAttribute("memberRequests",    reqDAO.getStudentRequests(memberId));

            // Latest 3 active borrows only
            List<BorrowRecord> active = bookDAO.getActiveBorrowsWithDue(memberId);
            req.setAttribute("activeBorrows",
                    active.size() > 3 ? active.subList(0, 3) : active);

            // Latest 3 returned books only
            List<BorrowRecord> history = bookDAO.getBorrowHistory(memberId);
            java.util.List<BorrowRecord> returned = new java.util.ArrayList<>();
            for (BorrowRecord r : history) {
                if (r.getReturnDate() != null) {
                    returned.add(r);
                    if (returned.size() == 3) break;
                }
            }
            req.setAttribute("borrowHistory", returned);
        }
    }
}
