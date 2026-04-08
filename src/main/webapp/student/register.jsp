<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.BorrowRecord" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"student".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<BorrowRecord> activeBooks =
            (List<BorrowRecord>) request.getAttribute("activeBooks");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Student Dashboard - LibraryMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background:#0a0a1a; color:white; font-family:'Segoe UI',sans-serif; min-height:100vh; }
        .sidebar { width:240px; background:#0d1b2a; min-height:100vh; position:fixed; top:0; left:0; display:flex; flex-direction:column; border-right:1px solid rgba(255,255,255,0.06); }
        .sidebar-logo { padding:24px 20px 16px; font-size:1.3rem; font-weight:700; color:#3498db; border-bottom:1px solid rgba(255,255,255,0.06); }
        .sidebar-logo span { color:white; font-weight:300; }
        .sidebar-user { padding:16px 20px; border-bottom:1px solid rgba(255,255,255,0.06); }
        .badge-student { background:#3498db; border-radius:6px; padding:2px 8px; font-size:0.7rem; font-weight:600; letter-spacing:1px; }
        .nav-link-custom { display:flex; align-items:center; gap:12px; padding:12px 20px; color:rgba(255,255,255,0.6); text-decoration:none; transition:all 0.2s; border-left:3px solid transparent; }
        .nav-link-custom:hover, .nav-link-custom.active { color:white; background:rgba(52,152,219,0.1); border-left-color:#3498db; }
        .nav-link-custom i { width:18px; }
        .main-content { margin-left:240px; padding:30px; }
        .btn-getback { display:block; background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:12px; padding:14px; color:white; font-weight:700; font-size:1rem; text-align:center; text-decoration:none; margin:0 16px 20px; transition:all 0.3s; }
        .btn-getback:hover { transform:translateY(-2px); box-shadow:0 8px 20px rgba(233,69,96,0.4); color:white; }
        .quick-actions { display:flex; gap:14px; margin-bottom:28px; flex-wrap:wrap; }
        .qa-btn { display:flex; align-items:center; gap:8px; padding:10px 18px; border-radius:10px; text-decoration:none; font-size:0.85rem; font-weight:600; transition:all 0.2s; }
        .qa-search  { background:rgba(52,152,219,0.15); color:#3498db; border:1px solid rgba(52,152,219,0.3); }
        .qa-search:hover  { background:rgba(52,152,219,0.25); color:#3498db; }
        .qa-request { background:rgba(155,89,182,0.15); color:#9b59b6; border:1px solid rgba(155,89,182,0.3); }
        .qa-request:hover { background:rgba(155,89,182,0.25); color:#9b59b6; }
        .section-title { font-weight:700; font-size:1.05rem; color:rgba(255,255,255,0.8); margin-bottom:16px; display:flex; align-items:center; gap:10px; }
        .count-badge { background:rgba(46,204,113,0.15); color:#2ecc71; border:1px solid rgba(46,204,113,0.3); border-radius:20px; padding:2px 12px; font-size:0.78rem; }
        .active-books-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(260px,1fr)); gap:14px; }
        .active-book-card { background:#0d1b2a; border-radius:14px; border:1px solid rgba(46,204,113,0.2); padding:18px; transition:all 0.2s; }
        .active-book-card:hover { border-color:rgba(46,204,113,0.4); transform:translateY(-2px); }
        .active-book-card .book-title { font-weight:700; font-size:0.95rem; margin-bottom:4px; }
        .active-book-card .book-author { font-size:0.78rem; color:rgba(255,255,255,0.4); margin-bottom:12px; }
        .meta-row { display:flex; justify-content:space-between; align-items:center; font-size:0.8rem; margin-bottom:6px; }
        .meta-label { color:rgba(255,255,255,0.4); }
        .due-ok      { color:#2ecc71; font-weight:700; }
        .due-warn    { color:#f39c12; font-weight:700; }
        .due-overdue { color:#e74c3c; font-weight:700; }
        .empty-state { text-align:center; padding:50px 20px; color:rgba(255,255,255,0.3); background:#0d1b2a; border-radius:14px; border:1px solid rgba(255,255,255,0.06); }
        .empty-state i { font-size:3rem; display:block; margin-bottom:12px; color:rgba(52,152,219,0.3); }
    </style>
</head>
<body>
<div class="sidebar">
    <div class="sidebar-logo"><i class="fas fa-book-open me-2"></i>Library<span>MS</span></div>
    <div class="sidebar-user">
        <div style="font-size:0.85rem; color:rgba(255,255,255,0.5);">Logged in as</div>
        <div style="font-weight:600; margin:2px 0;"><%= user.getFullName() %></div>
        <span class="badge-student">STUDENT</span>
    </div>
    <nav style="flex:1; padding-top:12px;">
        <a href="<%= ctx %>/student/dashboard"   class="nav-link-custom active"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
        <a href="<%= ctx %>/student/searchBooks" class="nav-link-custom"><i class="fas fa-search"></i> Search Books</a>
        <a href="<%= ctx %>/student/requestBook" class="nav-link-custom"><i class="fas fa-paper-plane"></i> Request Book</a>
    </nav>
    <a href="<%= ctx %>/logout" class="btn-getback">
        <i class="fas fa-arrow-left me-2"></i>Get Back
    </a>
</div>

<div class="main-content">
    <div style="margin-bottom:24px;">
        <h2 style="font-weight:700; font-size:1.5rem; margin-bottom:2px;">
            Hello, <%= user.getFullName() %> 📚
        </h2>
        <p style="color:rgba(255,255,255,0.4); margin:0;">Your Library Dashboard</p>
    </div>

    <div class="quick-actions">
        <a href="<%= ctx %>/student/searchBooks" class="qa-btn qa-search">
            <i class="fas fa-search"></i> Search Books
        </a>
        <a href="<%= ctx %>/student/requestBook" class="qa-btn qa-request">
            <i class="fas fa-paper-plane"></i> Request / Return a Book
        </a>
    </div>

    <div class="section-title">
        <i class="fas fa-book-open" style="color:#2ecc71;"></i>
        Currently Borrowed Books
        <span class="count-badge">
            <%= activeBooks != null ? activeBooks.size() : 0 %> active
        </span>
    </div>

    <% if (activeBooks != null && !activeBooks.isEmpty()) { %>
    <div class="active-books-grid">
        <% for (BorrowRecord rec : activeBooks) {
            long days = (System.currentTimeMillis() - rec.getBorrowDate().getTime()) / (1000L * 60 * 60 * 24);
            long daysLeft = 14 - days;
            boolean overdue = days > 14;
            double fine = overdue ? (days - 14) * 5.0 : 0.0;
            String dueClass = overdue ? "due-overdue" : daysLeft <= 3 ? "due-warn" : "due-ok";
        %>
        <div class="active-book-card">
            <div style="color:rgba(46,204,113,0.6); font-size:1.3rem; margin-bottom:10px;">
                <i class="fas fa-book"></i>
            </div>
            <div class="book-title"><%= rec.getBookTitle() %></div>
            <div class="book-author">Borrowed: <%= rec.getBorrowDate().toString().substring(0,10) %></div>
            <div class="meta-row">
                <span class="meta-label">Days kept</span>
                <span style="font-weight:600;"><%= days %> days</span>
            </div>
            <div class="meta-row">
                <span class="meta-label">Due status</span>
                <span class="<%= dueClass %>">
                    <% if (overdue) { %>⚠️ Overdue by <%= days - 14 %> days
                    <% } else { %><%= daysLeft %> day<%= daysLeft != 1 ? "s" : "" %> left<% } %>
                </span>
            </div>
            <% if (overdue) { %>
            <div class="meta-row">
                <span class="meta-label">Fine</span>
                <span class="due-overdue">Rs. <%= String.format("%.0f", fine) %></span>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>
    <% } else { %>
    <div class="empty-state">
        <i class="fas fa-book-open"></i>
        No books currently borrowed.
        <div style="margin-top:8px; font-size:0.85rem;">
            Go to <a href="<%= ctx %>/student/requestBook" style="color:#9b59b6;">Request Book</a> to borrow one.
        </div>
    </div>
    <% } %>
</div>
</body>
</html>
