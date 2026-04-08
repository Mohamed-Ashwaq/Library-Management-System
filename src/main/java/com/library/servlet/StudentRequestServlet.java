package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.BookRequestDAO;
import com.library.model.Book;
import com.library.model.BookRequest;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/student/requestBook")
public class StudentRequestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        if (!"student".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        loadPage(req, resp, user);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        if (!"student".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }

        String action = req.getParameter("action");
        if ("return".equalsIgnoreCase(action)) {
            handleReturnRequest(req, resp, user);
            return;
        }

        BookDAO bookDAO       = new BookDAO();
        BookRequestDAO reqDAO = new BookRequestDAO();
        int bookId;
        try {
            bookId = Integer.parseInt(req.getParameter("bookId"));
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Invalid book request.");
            loadPage(req, resp, user);
            return;
        }

        boolean hasUnpaidFines = bookDAO.hasUnpaidFines(user.getId());
        if (hasUnpaidFines) {
            double fine = bookDAO.getTotalUnpaidFine(user.getId());
            req.setAttribute("blockError",
                    "FINE_PENDING:" + String.format("%.0f", fine));
            loadPage(req, resp, user); return;
        }

        int activeBorrows = bookDAO.getActiveBorrowCount(user.getId());
        if (activeBorrows >= 3) {
            req.setAttribute("blockError", "LIMIT_EXCEEDED");
            loadPage(req, resp, user); return;
        }

        int pendingRequests = reqDAO.getStudentPendingCount(user.getId());
        if (pendingRequests >= 3) {
            req.setAttribute("blockError",
                    "REQUEST_LIMIT:" + pendingRequests);
            loadPage(req, resp, user); return;
        }

        String result = reqDAO.sendRequest(user.getId(), bookId);
        switch (result) {
            case "SUCCESS":
                req.setAttribute("message",
                        "✅ Request sent successfully! Admin will review shortly.");
                break;
            case "ALREADY_REQUESTED":
                req.setAttribute("error",
                        "You already have a pending request for this book.");
                break;
            case "ALREADY_BORROWED":
                req.setAttribute("error",
                        "You have already borrowed this book.");
                break;
            default:
                req.setAttribute("error", "Something went wrong. Try again.");
        }
        loadPage(req, resp, user);
    }

    private void loadPage(HttpServletRequest req,
                          HttpServletResponse resp, User user)
            throws ServletException, IOException {
        BookDAO bookDAO       = new BookDAO();
        BookRequestDAO reqDAO = new BookRequestDAO();

        req.setAttribute("books",
                bookDAO.getAllBooks());
        req.setAttribute("activeBorrowCount",
                bookDAO.getActiveBorrowCount(user.getId()));
        req.setAttribute("borrowsForReturn",                    // FIXED: was "rreq" typo
                bookDAO.getActiveBorrowsWithDue(user.getId()));
        req.setAttribute("hasUnpaidFines",
                bookDAO.hasUnpaidFines(user.getId()));
        req.setAttribute("totalUnpaidFine",
                bookDAO.getTotalUnpaidFine(user.getId()));
        req.setAttribute("pendingRequests",
                reqDAO.getStudentPendingCount(user.getId()));
        req.setAttribute("myRequests",
                reqDAO.getStudentRequests(user.getId()));
        req.setAttribute("pendingReturnBorrowIds",
                reqDAO.getPendingReturnBorrowRecordIds(user.getId()));

        req.getRequestDispatcher("/student/requestBook.jsp")
                .forward(req, resp);
    }

    private void handleReturnRequest(HttpServletRequest req,
                                     HttpServletResponse resp,
                                     User user)
            throws ServletException, IOException {
        String returnTo = req.getParameter("returnTo");

        int borrowRecordId;
        try {
            borrowRecordId = Integer.parseInt(req.getParameter("borrowRecordId"));
        } catch (NumberFormatException e) {
            dispatchAfterReturn(req, resp, user, returnTo,
                    null, "Invalid return request.");
            return;
        }

        BookRequestDAO reqDAO = new BookRequestDAO();
        String result = reqDAO.sendReturnRequest(user.getId(), borrowRecordId);

        if ("SUCCESS".equals(result)) {
            dispatchAfterReturn(req, resp, user, returnTo,
                    "Return request sent. Admin will review and confirm the return.", null);
        } else if ("ALREADY_REQUESTED".equals(result)) {
            dispatchAfterReturn(req, resp, user, returnTo,
                    null, "A return request is already pending for this book.");
        } else if ("NOT_FOUND".equals(result)) {
            dispatchAfterReturn(req, resp, user, returnTo,
                    null, "Borrow record not found or already returned.");
        } else {
            dispatchAfterReturn(req, resp, user, returnTo,
                    null, "Could not send return request. Please try again.");
        }
    }

    private void dispatchAfterReturn(HttpServletRequest req,
                                     HttpServletResponse resp,
                                     User user,
                                     String returnTo,
                                     String message,
                                     String error)
            throws ServletException, IOException {
        if ("dashboard".equalsIgnoreCase(returnTo)) {
            HttpSession session = req.getSession();
            if (message != null) {
                session.setAttribute("studentDashboardMessage", message);
            }
            if (error != null) {
                session.setAttribute("studentDashboardError", error);
            }
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        if (message != null) {
            req.setAttribute("message", message);
        }
        if (error != null) {
            req.setAttribute("error", error);
        }
        loadPage(req, resp, user);
    }
}