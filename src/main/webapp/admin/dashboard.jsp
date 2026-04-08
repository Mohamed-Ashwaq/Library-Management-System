<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - LibraryMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background:#0f0f1a; color:white; font-family:'Segoe UI',sans-serif; min-height:100vh; }
        .sidebar { width:240px; background:#16213e; min-height:100vh; position:fixed; top:0; left:0; display:flex; flex-direction:column; border-right:1px solid rgba(255,255,255,0.08); }
        .sidebar-logo { padding:24px 20px 16px; font-size:1.3rem; font-weight:700; color:#e94560; border-bottom:1px solid rgba(255,255,255,0.08); }
        .sidebar-logo span { color:white; font-weight:300; }
        .sidebar-user { padding:16px 20px; border-bottom:1px solid rgba(255,255,255,0.08); }
        .badge-admin { background:#e94560; border-radius:6px; padding:2px 8px; font-size:0.7rem; font-weight:600; letter-spacing:1px; }
        .nav-link-custom { display:flex; align-items:center; gap:12px; padding:12px 20px; color:rgba(255,255,255,0.6); text-decoration:none; transition:all 0.2s; border-left:3px solid transparent; }
        .nav-link-custom:hover, .nav-link-custom.active { color:white; background:rgba(233,69,96,0.1); border-left-color:#e94560; }
        .nav-link-custom i { width:18px; }
        .notif-badge { background:#e94560; color:white; border-radius:50%; width:18px; height:18px; font-size:0.65rem; display:inline-flex; align-items:center; justify-content:center; font-weight:700; margin-left:auto; }
        .main-content { margin-left:240px; padding:30px; }
        .page-header { margin-bottom:28px; }
        .page-header h2 { font-weight:700; font-size:1.6rem; }
        .page-header p { color:rgba(255,255,255,0.4); font-size:0.9rem; margin:0; }
        .dash-card { background:#16213e; border-radius:16px; border:1px solid rgba(255,255,255,0.06); padding:24px; text-align:center; cursor:pointer; transition:all 0.3s; text-decoration:none; color:white; display:block; position:relative; }
        .dash-card:hover { transform:translateY(-4px); box-shadow:0 12px 30px rgba(0,0,0,0.4); color:white; }
        .dash-card .icon { font-size:2.5rem; margin-bottom:12px; }
        .dash-card h5 { font-weight:600; margin-bottom:4px; }
        .dash-card p { color:rgba(255,255,255,0.4); font-size:0.85rem; margin:0; }
        .card-logs .icon     { color:#f39c12; }
        .card-register .icon { color:#1abc9c; }
        .card-add .icon      { color:#9b59b6; }
        .card-requests .icon { color:#e94560; }
        .card-notif-badge { position:absolute; top:14px; right:14px; background:#e94560; color:white; border-radius:50%; width:26px; height:26px; font-size:0.75rem; display:flex; align-items:center; justify-content:center; font-weight:700; }
        .logout-btn { margin:auto 20px 20px; background:rgba(233,69,96,0.1); border:1px solid rgba(233,69,96,0.3); color:#e94560; border-radius:10px; padding:10px; text-align:center; cursor:pointer; text-decoration:none; display:block; font-size:0.9rem; transition:all 0.2s; }
        .logout-btn:hover { background:rgba(233,69,96,0.2); color:#e94560; }
    </style>
</head>
<body>
<div class="sidebar">
    <div class="sidebar-logo"><i class="fas fa-book-open me-2"></i>Library<span>MS</span></div>
    <div class="sidebar-user">
        <div style="font-size:0.85rem; color:rgba(255,255,255,0.5);">Logged in as</div>
        <div style="font-weight:600; margin:2px 0;"><%= user.getFullName() %></div>
        <span class="badge-admin">ADMIN</span>
    </div>
    <nav style="flex:1; padding-top:12px;">
        <a href="<%= ctx %>/admin/dashboard" class="nav-link-custom active">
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
        <a href="<%= ctx %>/admin/bookRequests" class="nav-link-custom">
            <i class="fas fa-bell"></i> Book Requests
            <% if (pendingCount > 0) { %>
            <span class="notif-badge"><%= pendingCount %></span>
            <% } %>
        </a>
    </nav>
    <a href="<%= ctx %>/logout" class="logout-btn">
        <i class="fas fa-sign-out-alt me-2"></i>Logout
    </a>
</div>

<div class="main-content">
    <div class="page-header">
        <h2>Welcome back, <%= user.getFullName() %> 👋</h2>
        <p>Admin Control Panel — Library Management System</p>
    </div>
    <div class="row g-4">
        <div class="col-md-3">
            <a href="<%= ctx %>/admin/logs" class="dash-card card-logs">
                <div class="icon"><i class="fas fa-clipboard-list"></i></div>
                <h5>Entry / Exit Logs</h5>
                <p>View student entry and exit history</p>
            </a>
        </div>
        <div class="col-md-3">
            <a href="<%= ctx %>/admin/registerMember" class="dash-card card-register">
                <div class="icon"><i class="fas fa-user-plus"></i></div>
                <h5>Register Member</h5>
                <p>Add new student to the library system</p>
            </a>
        </div>
        <div class="col-md-3">
            <a href="<%= ctx %>/admin/addBook" class="dash-card card-add">
                <div class="icon"><i class="fas fa-plus-circle"></i></div>
                <h5>Add / Delete Book</h5>
                <p>Add new books or remove existing ones</p>
            </a>
        </div>
        <div class="col-md-3">
            <a href="<%= ctx %>/admin/bookRequests" class="dash-card card-requests">
                <% if (pendingCount > 0) { %>
                <div class="card-notif-badge"><%= pendingCount %></div>
                <% } %>
                <div class="icon"><i class="fas fa-bell"></i></div>
                <h5>Book Requests</h5>
                <p>Accept or decline student book requests</p>
            </a>
        </div>
    </div>
</div>
</body>
</html>