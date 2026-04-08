<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<User> members = (List<User>) request.getAttribute("members");
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register Member - Admin</title>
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
        .logout-btn { margin:auto 20px 20px; background:rgba(233,69,96,0.1); border:1px solid rgba(233,69,96,0.3); color:#e94560; border-radius:10px; padding:10px; text-align:center; text-decoration:none; display:block; font-size:0.9rem; }
        .logout-btn:hover { background:rgba(233,69,96,0.2); color:#e94560; }
        .form-card { background:#16213e; border-radius:16px; border:1px solid rgba(255,255,255,0.06); padding:28px; margin-bottom:30px; }
        .form-card h5 { font-weight:700; margin-bottom:20px; color:white; }
        .form-control { background:rgba(255,255,255,0.07); border:1px solid rgba(255,255,255,0.12); color:white; border-radius:10px; padding:10px 14px; }
        .form-control:focus { background:rgba(255,255,255,0.1); border-color:#3498db; color:white; box-shadow:0 0 0 0.2rem rgba(52,152,219,0.2); }
        .form-control::placeholder { color:rgba(255,255,255,0.3); }
        .form-label { color:rgba(255,255,255,0.7); font-size:0.85rem; margin-bottom:6px; }
        .password-wrapper { position:relative; }
        .toggle-pw { position:absolute; right:12px; top:50%; transform:translateY(-50%); background:none; border:none; color:rgba(255,255,255,0.4); cursor:pointer; }
        .toggle-pw:hover { color:white; }
        .btn-register-member { background:linear-gradient(135deg,#3498db,#2980b9); border:none; border-radius:10px; padding:11px 28px; color:white; font-weight:700; font-size:0.95rem; cursor:pointer; transition:all 0.3s; }
        .btn-register-member:hover { transform:translateY(-2px); box-shadow:0 6px 16px rgba(52,152,219,0.4); }
        .alert-success-custom { background:rgba(46,204,113,0.15); border:1px solid rgba(46,204,113,0.4); color:#2ecc71; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .alert-error-custom   { background:rgba(231,76,60,0.15); border:1px solid rgba(231,76,60,0.4); color:#e74c3c; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .section-title { font-weight:700; font-size:1.1rem; margin-bottom:16px; color:white; }
        .avatar { width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg,#3498db,#2ecc71); display:inline-flex; align-items:center; justify-content:center; font-weight:700; font-size:0.9rem; flex-shrink:0; color:white; }

        /* ── CSS Grid Members Table (Bootstrap-proof) ── */
        .members-grid { background:#16213e; border-radius:14px; border:1px solid rgba(255,255,255,0.06); overflow:hidden; }
        .members-header {
            display: grid;
            grid-template-columns: 46px 1fr 140px 180px 160px 160px;
            background: #0f3460;
            padding: 13px 16px;
            gap: 8px;
        }
        .members-header span {
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            color: rgba(255,255,255,0.55);
        }
        .member-row {
            display: grid;
            grid-template-columns: 46px 1fr 140px 180px 160px 160px;
            padding: 12px 16px;
            gap: 8px;
            border-bottom: 1px solid rgba(255,255,255,0.05);
            align-items: center;
            transition: background 0.15s;
        }
        .member-row:last-child { border-bottom: none; }
        .member-row:hover { background: rgba(255,255,255,0.03); }

        /* All cells white by default */
        .member-row > div { color: #ffffff !important; font-size: 0.88rem; }
        .cell-num  { color: rgba(255,255,255,0.3) !important; font-size: 0.82rem; }
        .cell-name { display:flex; align-items:center; gap:10px; }
        .cell-name-text { font-weight: 600; color: #ffffff !important; }
        .cell-user { color: rgba(255,255,255,0.6) !important; font-size: 0.85rem; }
        .cell-email { color: rgba(255,255,255,0.5) !important; font-size: 0.82rem; word-break:break-all; }
        .cell-date { color: rgba(255,255,255,0.4) !important; font-size: 0.78rem; }
        .cell-pass { color: rgba(255,255,255,0.35) !important; font-size: 0.8rem; font-family: monospace; letter-spacing:1px; }

        .empty-state { padding:40px; text-align:center; color:rgba(255,255,255,0.3); }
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
        <a href="<%= ctx %>/admin/dashboard" class="nav-link-custom">
            <i class="fas fa-tachometer-alt"></i> Dashboard
        </a>
        <a href="<%= ctx %>/admin/logs" class="nav-link-custom">
            <i class="fas fa-clipboard-list"></i> Entry/Exit Logs
        </a>
        <a href="<%= ctx %>/admin/registerMember" class="nav-link-custom active">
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
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-user-plus me-2" style="color:#3498db;"></i>Register New Member
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:24px;">
        Create a new student account for the library system
    </p>

    <% if (request.getAttribute("message") != null) { %>
    <div class="alert-success-custom">
        <i class="fas fa-check-circle me-2"></i><%= request.getAttribute("message") %>
    </div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error-custom">
        <i class="fas fa-exclamation-circle me-2"></i><%= request.getAttribute("error") %>
    </div>
    <% } %>

    <div class="form-card">
        <h5><i class="fas fa-user-plus me-2" style="color:#3498db;"></i>New Student Details</h5>
        <form action="<%= ctx %>/admin/registerMember" method="post">
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-user me-1"></i> Full Name *</label>
                    <input type="text" name="fullName" class="form-control"
                           placeholder="Enter student's full name" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-at me-1"></i> Username *</label>
                    <input type="text" name="username" class="form-control"
                           placeholder="Choose a username" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-envelope me-1"></i> Email</label>
                    <input type="email" name="email" class="form-control"
                           placeholder="Student's email (optional)">
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-lock me-1"></i> Password *</label>
                    <div class="password-wrapper">
                        <input type="password" name="password" id="pwField"
                               class="form-control" placeholder="Set a password"
                               required style="padding-right:40px;">
                        <button type="button" class="toggle-pw" onclick="togglePw()">
                            <i class="fas fa-eye" id="pwEye"></i>
                        </button>
                    </div>
                </div>
                <div class="col-12">
                    <button type="submit" class="btn-register-member">
                        <i class="fas fa-user-plus me-2"></i>Register Member
                    </button>
                </div>
            </div>
        </form>
    </div>

    <div class="section-title">
        <i class="fas fa-users me-2" style="color:#3498db;"></i>
        All Registered Students
        <span style="background:rgba(52,152,219,0.2); border-radius:20px;
                     padding:2px 10px; font-size:0.8rem; margin-left:8px; color:#3498db;">
            <%= members != null ? members.size() : 0 %> members
        </span>
    </div>

    <!-- CSS Grid Table — Bootstrap cannot touch these colors -->
    <div class="members-grid">
        <!-- Header -->
        <div class="members-header">
            <span>#</span>
            <span>Member</span>
            <span>Username</span>
            <span>Email</span>
            <span>Password</span>
            <span>Registered On</span>
        </div>

        <!-- Rows -->
        <% if (members != null && !members.isEmpty()) {
            int i = 1;
            for (User m : members) {
                String initials = m.getFullName() != null && !m.getFullName().isEmpty()
                        ? String.valueOf(m.getFullName().charAt(0)).toUpperCase() : "?";
                String email = m.getEmail() != null && !m.getEmail().isEmpty() ? m.getEmail() : "—";
                String createdAt = m.getCreatedAt() != null
                        ? m.getCreatedAt().toString().substring(0, 19) : "—";
                // Show masked password or plain if your model stores it
                String password = m.getPassword() != null && !m.getPassword().isEmpty()
                        ? m.getPassword() : "—";
        %>
        <div class="member-row">
            <div class="cell-num"><%= i++ %></div>
            <div class="cell-name">
                <div class="avatar"><%= initials %></div>
                <div class="cell-name-text"><%= m.getFullName() %></div>
            </div>
            <div class="cell-user">@<%= m.getUsername() %></div>
            <div class="cell-email"><%= email %></div>
            <div class="cell-pass"><%= password %></div>
            <div class="cell-date"><%= createdAt %></div>
        </div>
        <% } } else { %>
        <div class="empty-state">
            <i class="fas fa-users" style="font-size:2rem; display:block; margin-bottom:10px; opacity:0.3;"></i>
            No members registered yet.
        </div>
        <% } %>
    </div>
</div>

<script>
    function togglePw() {
        const f = document.getElementById('pwField');
        const e = document.getElementById('pwEye');
        if (f.type === 'password') {
            f.type = 'text'; e.className = 'fas fa-eye-slash';
        } else {
            f.type = 'password'; e.className = 'fas fa-eye';
        }
    }
</script>
</body>
</html>
