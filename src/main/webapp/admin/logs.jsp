<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<Map<String, String>> logs =
            (List<Map<String, String>>) request.getAttribute("logs");
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Entry/Exit Logs - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        * { box-sizing:border-box; }
        body { background:#0f0f1a; color:white; font-family:'Segoe UI',sans-serif; min-height:100vh; margin:0; }
        .sidebar { width:240px; background:#16213e; min-height:100vh; position:fixed; top:0; left:0; display:flex; flex-direction:column; border-right:1px solid rgba(255,255,255,0.08); z-index:100; }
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

        /* Page header */
        .page-header { margin-bottom:24px; }
        .page-header h2 { font-weight:700; font-size:1.5rem; margin-bottom:4px; }
        .page-header p  { color:rgba(255,255,255,0.4); margin:0; font-size:0.88rem; }

        /* Stats bar */
        .stats-bar { display:flex; gap:14px; margin-bottom:22px; flex-wrap:wrap; }
        .stat-card { background:#16213e; border-radius:12px; padding:14px 20px; border:1px solid rgba(255,255,255,0.06); display:flex; align-items:center; gap:12px; }
        .stat-card .stat-icon { font-size:1.4rem; }
        .stat-card .stat-val { font-size:1.3rem; font-weight:800; line-height:1; }
        .stat-card .stat-lbl { font-size:0.75rem; color:rgba(255,255,255,0.4); margin-top:2px; }

        /* ── DIV-BASED LOG TABLE (Bootstrap-proof) ── */
        .log-table { background:#16213e; border-radius:14px; border:1px solid rgba(255,255,255,0.06); overflow:hidden; }

        .log-header {
            display:grid;
            grid-template-columns: 40px 130px 180px 160px 160px 110px;
            background:#0f3460;
            padding:12px 16px;
            gap:8px;
        }
        .log-header span {
            font-size:0.73rem;
            font-weight:700;
            text-transform:uppercase;
            letter-spacing:0.5px;
            color:rgba(255,255,255,0.6);
        }

        .log-row {
            display:grid;
            grid-template-columns: 40px 130px 180px 160px 160px 110px;
            padding:11px 16px;
            gap:8px;
            border-bottom:1px solid rgba(255,255,255,0.05);
            align-items:center;
            background:#16213e;
            transition:background 0.15s;
        }
        .log-row:last-child { border-bottom:none; }
        .log-row:hover { background:rgba(255,255,255,0.04); }

        /* Still-inside rows get a subtle left accent */
        .log-row.still-inside { border-left:3px solid #2ecc71; }
        .log-row.exited        { border-left:3px solid rgba(255,255,255,0.08); }

        .cell-num      { color:rgba(255,255,255,0.35); font-size:0.82rem; }
        .cell-username { font-weight:600; color:#3498db; font-size:0.87rem; }
        .cell-name     { color:#ffffff; font-size:0.87rem; }
        .cell-entry    { font-size:0.82rem; color:rgba(255,255,255,0.7); }
        .cell-exit     { font-size:0.82rem; }
        .cell-duration { font-size:0.82rem; }

        /* Entry time line */
        .time-date { color:rgba(255,255,255,0.45); font-size:0.75rem; margin-top:2px; }

        /* Badges */
        .badge-still {
            background:rgba(46,204,113,0.15);
            color:#2ecc71;
            border:1px solid rgba(46,204,113,0.35);
            border-radius:20px;
            padding:3px 10px;
            font-size:0.75rem;
            font-weight:600;
            display:inline-flex;
            align-items:center;
            gap:5px;
            white-space:nowrap;
        }
        .badge-still .dot {
            width:6px; height:6px; border-radius:50%;
            background:#2ecc71;
            display:inline-block;
            animation:blink 1.4s infinite;
        }
        @keyframes blink { 0%,100%{opacity:1;} 50%{opacity:0.3;} }

        .badge-duration {
            background:rgba(52,152,219,0.12);
            color:#3498db;
            border:1px solid rgba(52,152,219,0.25);
            border-radius:20px;
            padding:3px 10px;
            font-size:0.75rem;
            font-weight:600;
            white-space:nowrap;
        }
        .badge-active-dur {
            background:rgba(46,204,113,0.1);
            color:#2ecc71;
            border:1px solid rgba(46,204,113,0.2);
            border-radius:20px;
            padding:3px 10px;
            font-size:0.75rem;
            font-weight:600;
            white-space:nowrap;
        }
        .exit-time-text { color:rgba(255,255,255,0.6); }
        .dash { color:rgba(255,255,255,0.25); }

        .empty-state { padding:50px; text-align:center; color:rgba(255,255,255,0.3); }
        .empty-state i { font-size:3rem; display:block; margin-bottom:12px; opacity:0.3; }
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
        <a href="<%= ctx %>/admin/logs" class="nav-link-custom active">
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
        <h2><i class="fas fa-clipboard-list me-2" style="color:#f39c12;"></i>Entry / Exit Logs</h2>
        <p>Last 40 student entry and exit records — updates in real time on each login/logout</p>
    </div>

    <%-- Quick Stats --%>
    <%
        int totalLogs   = logs != null ? logs.size() : 0;
        int activeCount = 0;
        int exitedCount = 0;
        if (logs != null) {
            for (Map<String,String> lg : logs) {
                if ("true".equals(lg.get("stillInside"))) activeCount++;
                else exitedCount++;
            }
        }
    %>
    <div class="stats-bar">
        <div class="stat-card">
            <div class="stat-icon" style="color:#f39c12;"><i class="fas fa-list"></i></div>
            <div>
                <div class="stat-val" style="color:#f39c12;"><%= totalLogs %></div>
                <div class="stat-lbl">Total Records</div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon" style="color:#2ecc71;"><i class="fas fa-door-open"></i></div>
            <div>
                <div class="stat-val" style="color:#2ecc71;"><%= activeCount %></div>
                <div class="stat-lbl">Currently Inside</div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon" style="color:rgba(255,255,255,0.4);"><i class="fas fa-door-closed"></i></div>
            <div>
                <div class="stat-val" style="color:rgba(255,255,255,0.6);"><%= exitedCount %></div>
                <div class="stat-lbl">Exited</div>
            </div>
        </div>
    </div>

    <%-- Log Table --%>
    <div class="log-table">

        <%-- Header --%>
        <div class="log-header">
            <span>#</span>
            <span>Username</span>
            <span>Full Name</span>
            <span>Entry Time</span>
            <span>Exit Time</span>
            <span>Duration</span>
        </div>

        <%-- Rows --%>
        <% if (logs != null && !logs.isEmpty()) {
            int i = 1;
            for (Map<String,String> log : logs) {
                boolean inside   = "true".equals(log.get("stillInside"));
                String entryTime = log.get("entryTime");
                String exitTime  = log.get("exitTime");
                String duration  = log.get("duration");

                // Split entry into date + time parts for display
                String entryDate = "", entryHour = "";
                if (entryTime != null && entryTime.length() >= 16) {
                    entryDate = entryTime.substring(0, 10);
                    entryHour = entryTime.substring(11, 16);
                }
                String exitDate = "", exitHour = "";
                if (exitTime != null && exitTime.length() >= 16) {
                    exitDate = exitTime.substring(0, 10);
                    exitHour = exitTime.substring(11, 16);
                }
        %>
        <div class="log-row <%= inside ? "still-inside" : "exited" %>">

            <div class="cell-num"><%= i++ %></div>

            <div class="cell-username">@<%= log.get("username") %></div>

            <div class="cell-name"><%= log.get("fullName") %></div>

            <div class="cell-entry">
                <div style="color:white; font-weight:600;"><%= entryHour %></div>
                <div class="time-date"><i class="fas fa-calendar-alt me-1"></i><%= entryDate %></div>
            </div>

            <div class="cell-exit">
                <% if (inside) { %>
                <span class="badge-still">
                        <span class="dot"></span> Still Inside
                    </span>
                <% } else { %>
                <div class="exit-time-text" style="font-weight:600;"><%= exitHour %></div>
                <div class="time-date"><i class="fas fa-calendar-alt me-1"></i><%= exitDate %></div>
                <% } %>
            </div>

            <div class="cell-duration">
                <% if (inside) { %>
                <span class="badge-active-dur">
                        <i class="fas fa-clock me-1"></i>Active
                    </span>
                <% } else if (duration != null) { %>
                <span class="badge-duration">
                        <i class="fas fa-hourglass-half me-1"></i><%= duration %>
                    </span>
                <% } else { %>
                <span class="dash">—</span>
                <% } %>
            </div>

        </div>
        <% } } else { %>
        <div class="empty-state">
            <i class="fas fa-clipboard-list"></i>
            No log entries yet. Students will appear here when they log in.
        </div>
        <% } %>

    </div>
</div>

</body>
</html>