package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/admin/memberSearch")
public class AdminMemberSearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.setStatus(401); return;
        }
        User admin = (User) session.getAttribute("user");
        if (!"admin".equals(admin.getRole())) {
            resp.setStatus(403); return;
        }

        String q = req.getParameter("q");
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        if (q == null || q.trim().isEmpty()) {
            out.print("[]"); return;
        }

        UserDAO dao = new UserDAO();
        List<User> results = dao.searchStudents(q.trim());

        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < results.size(); i++) {
            User u = results.get(i);
            if (i > 0) json.append(",");
            json.append("{")
                    .append("\"id\":").append(u.getId()).append(",")
                    .append("\"fullName\":\"").append(escape(u.getFullName())).append("\",")
                    .append("\"username\":\"").append(escape(u.getUsername())).append("\",")
                    .append("\"email\":\"").append(escape(u.getEmail() != null ? u.getEmail() : "")).append("\"")
                    .append("}");
        }
        json.append("]");
        out.print(json.toString());
    }

    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
