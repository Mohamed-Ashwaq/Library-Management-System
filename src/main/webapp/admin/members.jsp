<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="com.library.dao.UserDAO" %>
<%@ page import="java.util.*" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<Map<String,Object>> memberDetails =
            (List<Map<String,Object>>) request.getAttribute("memberDetails");
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Members - Admin</title>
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

        /* Search Bar */
        .search-bar { background:#16213e; border-radius:14px; padding:16px 20px; border:1px solid rgba(255,255,255,0.06); display:flex; gap:12px; align-items:center; margin-bottom:20px; position:relative; }
        .search-bar input { flex:1; background:transparent; border:none; color:white; font-size:0.95rem; outline:none; }
        .search-bar input::placeholder { color:rgba(255,255,255,0.3); }
        .search-bar i { color:rgba(255,255,255,0.3); }
        .btn-search { background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:8px; padding:8px 20px; color:white; font-weight:600; cursor:pointer; font-size:0.85rem; }
        .btn-clear { background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.1); border-radius:8px; padding:8px 14px; color:rgba(255,255,255,0.5); cursor:pointer; font-size:0.85rem; text-decoration:none; }
        .btn-clear:hover { color:white; }

        /* Live suggestions */
        .suggestions-box { position:absolute; top:100%; left:0; right:0; background:#16213e; border:1px solid rgba(233,69,96,0.3); border-radius:12px; margin-top:6px; max-height:250px; overflow-y:auto; z-index:999; display:none; box-shadow:0 12px 30px rgba(0,0,0,0.5); }
        .suggestion-item { padding:11px 18px; cursor:pointer; border-bottom:1px solid rgba(255,255,255,0.05); transition:background 0.15s; display:flex; align-items:center; gap:12px; }
        .suggestion-item:hover { background:rgba(233,69,96,0.1); }
        .sug-avatar { width:32px; height:32px; border-radius:50%; background:linear-gradient(135deg,#3498db,#2ecc71); display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; color:white; flex-shrink:0; }
        .sug-name { font-weight:600; font-size:0.88rem; color:white; }
        .sug-meta { font-size:0.75rem; color:rgba(255,255,255,0.4); }
        .highlight { color:#e94560; }
        .search-stats { font-size:0.85rem; color:rgba(255,255,255,0.4); margin-bottom:14px; }
        .search-stats span { color:#e94560; font-weight:600; }

        /* Badges */
        .badge-borrow { background:rgba(243,156,18,0.15); color:#f39c12; border-radius:20px; padding:2px 10px; font-size:0.73rem; border:1px solid rgba(243,156,18,0.3); display:inline-block; }
        .badge-fine   { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:2px 10px; font-size:0.73rem; border:1px solid rgba(231,76,60,0.3); display:inline-block; }
        .badge-ok     { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:2px 10px; font-size:0.73rem; border:1px solid rgba(46,204,113,0.3); display:inline-block; }
        .avatar { width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg,#3498db,#2ecc71); display:inline-flex; align-items:center; justify-content:center; font-weight:700; font-size:0.9rem; flex-shrink:0; color:white; }

        /* ── CSS Grid Members Table (Bootstrap-proof) ── */
        .members-grid { background:#16213e; border-radius:14px; border:1px solid rgba(255,255,255,0.06); overflow:hidden; }
        .members-header {
            display: grid;
            grid-template-columns: 46px 1fr 130px 170px 120px 100px 110px;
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
            grid-template-columns: 46px 1fr 130px 170px 120px 100px 110px;
            padding: 12px 16px;
            gap: 8px;
            border-bottom: 1px solid rgba(255,255,255,0.05);
            align-items: center;
            transition: background 0.15s;
        }
        .member-row:last-child { border-bottom: none; }
        .member-row:hover { background: rgba(255,255,255,0.03); }

        .member-row > div { color: #ffffff !important; font-size: 0.88rem; }
        .cell-num  { color: rgba(255,255,255,0.3) !important; font-size:0.82rem; }
        .cell-name-wrap { display:flex; align-items:center; gap:10px; }
        .cell-name-text { font-weight:600; color:#ffffff !important; }
        .cell-user  { color: rgba(255,255,255,0.6) !important; font-size:0.85rem; }
        .cell-email { color: rgba(255,255,255,0.5) !important; font-size:0.82rem; word-break:break-all; }
        .cell-date  { color: rgba(255,255,255,0.4) !important; font-size:0.78rem; }
        .cell-center { text-align:center; }
        .empty-state { padding:40px; text-align:center; color:rgba(255,255,255,0.3); }
    </style>
</head>
<body>

<!-- ── Sidebar ── -->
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

<!-- ── Main Content ── -->
<div class="main-content">
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-users me-2" style="color:#3498db;"></i>Registered Members
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:20px;">
        All student accounts — search by name, username or email
    </p>

    <!-- Search Bar -->
    <form action="<%= ctx %>/admin/members" method="get">
        <div class="search-bar" id="searchWrapper">
            <i class="fas fa-search"></i>
            <input type="text" name="keyword" id="memberSearch"
                   placeholder="Search by name, username or email..."
                   value="<%= keyword %>" autocomplete="off">
            <button type="submit" class="btn-search">
                <i class="fas fa-search me-1"></i>Search
            </button>
            <% if (!keyword.isEmpty()) { %>
            <a href="<%= ctx %>/admin/members" class="btn-clear">
                <i class="fas fa-times me-1"></i>Clear
            </a>
            <% } %>
            <div class="suggestions-box" id="memberSuggestBox"></div>
        </div>
    </form>

    <!-- Stats -->
    <div class="search-stats">
        <% if (!keyword.isEmpty()) { %>
        Results for <span>"<%= keyword %>"</span> —
        <span><%= memberDetails != null ? memberDetails.size() : 0 %></span> member(s) found
        <% } else { %>
        Total: <span><%= memberDetails != null ? memberDetails.size() : 0 %></span> registered students
        <% } %>
    </div>

    <!-- CSS Grid Table — Bootstrap cannot override these colors -->
    <div class="members-grid">
        <!-- Header -->
        <div class="members-header">
            <span>#</span>
            <span>Member</span>
            <span>Username</span>
            <span>Email</span>
            <span>Registered On</span>
            <span style="text-align:center;">Borrows</span>
            <span style="text-align:center;">Fine</span>
        </div>

        <!-- Rows -->
        <% if (memberDetails != null && !memberDetails.isEmpty()) {
            int i = 1;
            for (Map<String,Object> m : memberDetails) {
                String name = (String) m.get("fullName");
                String initials = name != null && !name.isEmpty()
                        ? String.valueOf(name.charAt(0)).toUpperCase() : "?";
                int activeBorrows = (Integer) m.get("activeBorrows");
                double unpaidFine = (Double) m.get("unpaidFine");
                String email = m.get("email") != null ? (String) m.get("email") : "—";
        %>
        <div class="member-row">
            <div class="cell-num"><%= i++ %></div>
            <div class="cell-name-wrap">
                <div class="avatar"><%= initials %></div>
                <div class="cell-name-text"><%= name %></div>
            </div>
            <div class="cell-user">@<%= m.get("username") %></div>
            <div class="cell-email"><%= email.isEmpty() ? "—" : email %></div>
            <div class="cell-date"><%= m.get("createdAt") %></div>
            <div class="cell-center">
                <% if (activeBorrows > 0) { %>
                <span class="badge-borrow"><i class="fas fa-book me-1"></i><%= activeBorrows %>/3</span>
                <% } else { %>
                <span class="badge-ok">None</span>
                <% } %>
            </div>
            <div class="cell-center">
                <% if (unpaidFine > 0) { %>
                <span class="badge-fine"><i class="fas fa-coins me-1"></i>Rs. <%= String.format("%.0f", unpaidFine) %></span>
                <% } else { %>
                <span class="badge-ok"><i class="fas fa-check me-1"></i>Clear</span>
                <% } %>
            </div>
        </div>
        <% } } else { %>
        <div class="empty-state">
            <i class="fas fa-search" style="font-size:2rem; display:block; margin-bottom:10px; opacity:0.3;"></i>
            <% if (!keyword.isEmpty()) { %>
            No members found for "<%= keyword %>"
            <% } else { %>
            No members registered yet.
            <% } %>
        </div>
        <% } %>
    </div>
</div>

<script>
    const memberSearch = document.getElementById('memberSearch');
    const suggestBox   = document.getElementById('memberSuggestBox');

    const allMembers = [
        <% if (memberDetails != null) {
            for (int idx = 0; idx < memberDetails.size(); idx++) {
                Map<String,Object> m = memberDetails.get(idx); %>
        { name:"<%= ((String)m.get("fullName")).replace("\"","\\\"") %>",
            username:"<%= ((String)m.get("username")).replace("\"","\\\"") %>",
            email:"<%= ((String)m.get("email")).replace("\"","\\\"") %>",
            borrows:<%= m.get("activeBorrows") %>,
            fine:<%= m.get("unpaidFine") %> }
        <%= idx < memberDetails.size()-1 ? "," : "" %>
        <% } } %>
    ];

    memberSearch.addEventListener('input', function() {
        const q = this.value.trim().toLowerCase();
        if (q.length < 2) { suggestBox.style.display='none'; return; }

        const matches = allMembers.filter(m =>
            m.name.toLowerCase().includes(q) ||
            m.username.toLowerCase().includes(q) ||
            m.email.toLowerCase().includes(q)
        ).slice(0, 6);

        suggestBox.innerHTML = '';
        if (matches.length === 0) {
            suggestBox.innerHTML =
                `<div style="padding:12px 18px; color:rgba(255,255,255,0.3);
                             font-size:0.85rem; text-align:center;">
                     No members match "${q}"
                 </div>`;
        } else {
            matches.forEach(m => {
                const div = document.createElement('div');
                div.className = 'suggestion-item';
                const initials = m.name.charAt(0).toUpperCase();
                const fineTag  = m.fine > 0
                    ? `<span style="color:#e74c3c; font-size:0.73rem;">Fine: Rs.${m.fine.toFixed(0)}</span>`
                    : '';
                div.innerHTML = `
                    <div class="sug-avatar">${initials}</div>
                    <div>
                        <div class="sug-name">${highlightText(m.name, q)}</div>
                        <div class="sug-meta">@${m.username} · Borrows: ${m.borrows}/3 ${fineTag}</div>
                    </div>`;
                div.addEventListener('click', () => {
                    memberSearch.value = m.name;
                    suggestBox.style.display = 'none';
                    memberSearch.form.submit();
                });
                suggestBox.appendChild(div);
            });
        }
        suggestBox.style.display = 'block';
    });

    function highlightText(text, query) {
        const idx = text.toLowerCase().indexOf(query.toLowerCase());
        if (idx === -1) return text;
        return text.substring(0,idx) +
            `<span class="highlight">${text.substring(idx,idx+query.length)}</span>` +
            text.substring(idx+query.length);
    }

    document.addEventListener('click', e => {
        if (!e.target.closest('#searchWrapper'))
            suggestBox.style.display = 'none';
    });

    memberSearch.addEventListener('keydown', e => {
        if (e.key === 'Escape') suggestBox.style.display = 'none';
    });
</script>
</body>
</html>
