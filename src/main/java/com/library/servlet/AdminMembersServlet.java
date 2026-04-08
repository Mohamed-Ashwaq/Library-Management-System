package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/members")
public class AdminMembersServlet extends HttpServlet {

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

        String keyword = req.getParameter("keyword");
        UserDAO userDAO = new UserDAO();

        // Load member details with borrow info
        req.setAttribute("memberDetails",
                userDAO.getMemberDetails(keyword));
        req.setAttribute("keyword",
                keyword != null ? keyword : "");
        req.getRequestDispatcher("/admin/members.jsp").forward(req, resp);
    }
}