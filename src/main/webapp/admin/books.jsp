<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.Book" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<Book> books = (List<Book>) request.getAttribute("books");
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Books - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background:#0f0f1a; color:white; font-family:'Segoe UI',sans-serif; min-height:100vh; }
        .sidebar { width:240px; background:#16213e; min-height:100vh; position:fixed; top:0; left:0; display:flex; flex-direction:column; border-right:1px solid rgba(255,255,255,0.08); }
        .sidebar-logo { padding:24px 20px 16px; font-size:1.3rem; font-weight:700; color:#e94560; border-bottom:1px solid rgba(255,255,255,0.08); }
        .sidebar-logo span { color:white; font-weight:300; }
        .sidebar-user { padding:16px 20px; border-bottom:1px solid rgba(255,255,255,0.08); }
        .badge-admin { background:#e94560; border-radius:6px; padding:2px 8px; font-size:0.7rem; font-weight:600; }
        .nav-link-custom { display:flex; align-items:center; gap:12px; padding:12px 20px; color:rgba(255,255,255,0.6); text-decoration:none; transition:all 0.2s; border-left:3px solid transparent; }
        .nav-link-custom:hover, .nav-link-custom.active { color:white; background:rgba(233,69,96,0.1); border-left-color:#e94560; }
        .nav-link-custom i { width:18px; }
        .notif-badge { background:#e94560; color:white; border-radius:50%; width:18px; height:18px; font-size:0.65rem; display:inline-flex; align-items:center; justify-content:center; font-weight:700; margin-left:auto; }
        .main-content { margin-left:240px; padding:30px; }
        .page-header { margin-bottom:24px; }
        .page-header h2 { font-weight:700; font-size:1.5rem; }
        .page-header p { color:rgba(255,255,255,0.4); margin:0; }
        .table-custom { background:#16213e; border-radius:14px; overflow:hidden; border:1px solid rgba(255,255,255,0.06); }
        .table-custom table { margin:0; color:white; width:100%; }
        .table-custom thead th { background:#0f3460; color:rgba(255,255,255,0.7); border:none; font-size:0.8rem; text-transform:uppercase; padding:14px 16px; }
        .table-custom tbody tr { border-bottom:1px solid rgba(255,255,255,0.05); }
        .table-custom tbody tr:hover { background:rgba(255,255,255,0.03); }
        .table-custom tbody td { border:none; padding:12px 16px; font-size:0.9rem; vertical-align:middle; }
        .badge-avail { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(46,204,113,0.3); }
        .badge-unavail { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(231,76,60,0.3); }
        .logout-btn { margin:auto 20px 20px; background:rgba(233,69,96,0.1); border:1px solid rgba(233,69,96,0.3); color:#e94560; border-radius:10px; padding:10px; text-align:center; text-decoration:none; display:block; font-size:0.9rem; }
        .logout-btn:hover { background:rgba(233,69,96,0.2); color:#e94560; }
    </style>
</head>
<body>
<nav style="flex:1; padding-top:12px;">
    <a href="<%= ctx %>/admin/dashboard" class="nav-link-custom">
        <i class="fas fa-tachometer-alt"></i> Dashboard
    </a>
    <a href="<%= ctx %>/admin/logs" class="nav-link-custom">
        <i class="fas fa-clipboard-list"></i> Entry/Exit Logs
    </a>
    <a href="<%= ctx %>/admin/registerMember" class="nav-link-custom">
        <i class="fas fa-user-plus"></i> Register Member
    </a>
    <a href="<%= ctx %>/admin/addBook" class="nav-link-custom">
        <i class="fas fa-plus-circle"></i> Add / Delete Book
    </a>
</nav>
<div class="main-content">
    <div class="page-header">
        <h2><i class="fas fa-book me-2" style="color:#2ecc71;"></i>Book List</h2>
        <p>All books currently in the library</p>
    </div>
    <div class="table-custom">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Title</th>
                <th>Author</th>
                <th>Genre</th>
                <th>Total</th>
                <th>Available</th>
            </tr>
            </thead>
            <tbody>
            <% if (books != null && !books.isEmpty()) {
                int i = 1;
                for (Book b : books) { %>
            <tr>
                <td style="color:rgba(255,255,255,0.3);"><%= i++ %></td>
                <td style="font-weight:600;">
                    <i class="fas fa-book me-2"
                       style="color:rgba(52,152,219,0.6);"></i><%= b.getTitle() %>
                </td>
                <td style="color:rgba(255,255,255,0.6);"><%= b.getAuthor() %></td>
                <td>
                        <span style="background:rgba(52,152,219,0.1);
                                     border:1px solid rgba(52,152,219,0.3);
                                     border-radius:20px; padding:3px 10px;
                                     font-size:0.75rem; color:#3498db;">
                            <%= b.getGenre() %>
                        </span>
                </td>
                <td style="text-align:center;"><%= b.getQuantity() %></td>
                <td style="text-align:center;">
                    <% if (b.getAvailable() > 0) { %>
                    <span class="badge-avail">
                                <%= b.getAvailable() %> Available
                            </span>
                    <% } else { %>
                    <span class="badge-unavail">Not Available</span>
                    <% } %>
                </td>
            </tr>
            <% } } else { %>
            <tr>
                <td colspan="6" style="text-align:center; padding:30px;
                        color:rgba(255,255,255,0.3);">No books found.</td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>