<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.BorrowRecord" %>
<%@ page import="com.library.model.BookRequest" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"student".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<BorrowRecord> activeBooks =
            (List<BorrowRecord>) request.getAttribute("activeBooks");
    List<BookRequest> myRequests =
            (List<BookRequest>) request.getAttribute("myRequests");

    // Find the latest declined request that has an admin note (to show as notification)
    BookRequest latestDeclinedWithNote = null;
    if (myRequests != null) {
        for (BookRequest r : myRequests) {
            if ("declined".equals(r.getStatus())
                    && r.getAdminNote() != null
                    && !r.getAdminNote().isEmpty()) {
                latestDeclinedWithNote = r;
                break; // list is ordered by request_date DESC so first match = latest
            }
        }
    }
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
        .badge-student { background:#3498db; border-radius:6px; padding:2px 8px; font-size:0.7rem; font-weight:600; }
        .nav-link-custom { display:flex; align-items:center; gap:12px; padding:12px 20px; color:rgba(255,255,255,0.6); text-decoration:none; transition:all 0.2s; border-left:3px solid transparent; }
        .nav-link-custom:hover, .nav-link-custom.active { color:white; background:rgba(52,152,219,0.1); border-left-color:#3498db; }
        .nav-link-custom i { width:18px; }
        .main-content { margin-left:240px; padding:30px; }

        /* FIXED: was "Get back", now proper "Logout" button */
        .btn-logout { display:block; background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:12px; padding:14px; color:white; font-weight:700; font-size:1rem; text-align:center; text-decoration:none; margin:0 16px 20px; cursor:pointer; transition:all 0.3s; }
        .btn-logout:hover { transform:translateY(-2px); box-shadow:0 8px 20px rgba(233,69,96,0.4); color:white; }

        /* ── Decline notification banner ── */
        .decline-notification {
            background: rgba(231,76,60,0.1);
            border: 1px solid rgba(231,76,60,0.4);
            border-left: 4px solid #e74c3c;
            border-radius: 14px;
            padding: 18px 20px;
            margin-bottom: 24px;
            position: relative;
            animation: slideIn 0.4s ease;
        }
        @keyframes slideIn { from{opacity:0; transform:translateY(-8px);} to{opacity:1; transform:translateY(0);} }
        .decline-notification .notif-title {
            font-weight: 700;
            font-size: 0.95rem;
            color: #e74c3c;
            margin-bottom: 6px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .decline-notification .notif-book {
            font-size: 0.82rem;
            color: rgba(255,255,255,0.5);
            margin-bottom: 10px;
        }
        .decline-notification .notif-reason {
            background: rgba(0,0,0,0.25);
            border-radius: 8px;
            padding: 10px 14px;
            font-size: 0.85rem;
            color: rgba(255,255,255,0.8);
            white-space: pre-line;
            line-height: 1.6;
        }
        .decline-notification .notif-close {
            position: absolute;
            top: 14px;
            right: 16px;
            background: none;
            border: none;
            color: rgba(255,255,255,0.3);
            font-size: 1rem;
            cursor: pointer;
            transition: color 0.2s;
        }
        .decline-notification .notif-close:hover { color: #e74c3c; }

        /* Quick actions */
        .quick-actions { display:flex; gap:14px; margin-bottom:28px; flex-wrap:wrap; }
        .qa-btn { display:flex; align-items:center; gap:8px; padding:10px 18px; border-radius:10px; text-decoration:none; font-size:0.85rem; font-weight:600; transition:all 0.2s; }
        .qa-search  { background:rgba(52,152,219,0.15); color:#3498db; border:1px solid rgba(52,152,219,0.3); }
        .qa-search:hover  { background:rgba(52,152,219,0.25); color:#3498db; }
        .qa-request { background:rgba(155,89,182,0.15); color:#9b59b6; border:1px solid rgba(155,89,182,0.3); }
        .qa-request:hover { background:rgba(155,89,182,0.25); color:#9b59b6; }

        .section-title { font-weight:700; font-size:1rem; margin-bottom:14px; margin-top:30px; color:rgba(255,255,255,0.8); display:flex; align-items:center; gap:8px; }
        .count-badge { background:rgba(46,204,113,0.15); border-radius:20px; padding:2px 10px; font-size:0.78rem; color:#2ecc71; border:1px solid rgba(46,204,113,0.3); }

        .active-books-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(260px,1fr)); gap:14px; }
        .active-book-card { background:#0d1b2a; border-radius:14px; border:1px solid rgba(46,204,113,0.2); padding:18px; transition:all 0.2s; }
        .active-book-card:hover { border-color:rgba(46,204,113,0.4); transform:translateY(-2px); }
        .active-book-card .book-title { font-weight:700; font-size:0.95rem; margin-bottom:4px; }
        .active-book-card .book-date  { font-size:0.78rem; color:rgba(255,255,255,0.4); margin-bottom:12px; }
        .meta-row { display:flex; justify-content:space-between; align-items:center; font-size:0.8rem; margin-bottom:6px; }
        .meta-label { color:rgba(255,255,255,0.4); }
        .due-ok      { color:#2ecc71; font-weight:700; }
        .due-warn    { color:#f39c12; font-weight:700; }
        .due-overdue { color:#e74c3c; font-weight:700; }

        .req-table-card { background:#0d1b2a; border-radius:14px; border:1px solid rgba(255,255,255,0.06); overflow:hidden; }
        .req-table-card table { margin:0; color:white; width:100%; }
        .req-table-card thead th { background:#0f3460; color:rgba(255,255,255,0.7); border:none; font-size:0.78rem; text-transform:uppercase; padding:12px 16px; }
        .req-table-card tbody tr { border-bottom:1px solid rgba(255,255,255,0.04); }
        .req-table-card tbody tr:hover { background:rgba(255,255,255,0.02); }
        .req-table-card tbody td { border:none; padding:11px 16px; font-size:0.86rem; vertical-align:middle; }
        .status-pending  { background:rgba(243,156,18,0.15); color:#f39c12; border-radius:20px; padding:3px 10px; font-size:0.73rem; border:1px solid rgba(243,156,18,0.3); }
        .status-accepted { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:3px 10px; font-size:0.73rem; border:1px solid rgba(46,204,113,0.3); }
        .status-declined { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:3px 10px; font-size:0.73rem; border:1px solid rgba(231,76,60,0.3); }
        .type-borrow { background:rgba(155,89,182,0.15); color:#9b59b6; border-radius:20px; padding:2px 8px; font-size:0.72rem; border:1px solid rgba(155,89,182,0.3); }
        .type-return { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:2px 8px; font-size:0.72rem; border:1px solid rgba(46,204,113,0.3); }
        .admin-note-cell { font-size:0.8rem; color:#e74c3c; font-style:italic; white-space:pre-line; }

        .empty-state { text-align:center; padding:40px 20px; color:rgba(255,255,255,0.3); background:#0d1b2a; border-radius:14px; border:1px solid rgba(255,255,255,0.06); }
        .empty-state i { font-size:2.5rem; display:block; margin-bottom:10px; color:rgba(52,152,219,0.3); }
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
    <%-- FIXED: "Get back" → "Logout" --%>
    <a href="<%= ctx %>/logout" class="btn-logout">
        <i class="fas fa-sign-out-alt me-2"></i>Logout
    </a>
</div>

<div class="main-content">
    <div style="margin-bottom:24px;">
        <h2 style="font-weight:700; font-size:1.5rem; margin-bottom:2px;">
            Hello, <%= user.getFullName() %> 📚
        </h2>
        <p style="color:rgba(255,255,255,0.4); margin:0;">Your Library Dashboard</p>
    </div>

    <%--
        ═══ DECLINE NOTIFICATION BANNER ═══
        Appears at the top of the dashboard when the student's most recent
        declined request has an admin note attached to it.
        The student sees exactly WHY their request was declined.
        Dismissible via the × button (client-side only — reappears on page refresh
        until they have no more declined-with-note requests).
    --%>
    <% if (latestDeclinedWithNote != null) { %>
    <div class="decline-notification" id="declineNotifBanner">
        <button class="notif-close"
                onclick="document.getElementById('declineNotifBanner').style.display='none';"
                title="Dismiss">
            <i class="fas fa-times"></i>
        </button>
        <div class="notif-title">
            <i class="fas fa-exclamation-circle"></i>
            Your recent request was declined
        </div>
        <div class="notif-book">
            <i class="fas fa-<%= "return".equals(latestDeclinedWithNote.getRequestType()) ? "undo-alt" : "book" %> me-1"
               style="color:rgba(231,76,60,0.6);"></i>
            <strong><%= latestDeclinedWithNote.getBookTitle() %></strong>
            &nbsp;·&nbsp;
            <span style="text-transform:capitalize;"><%= latestDeclinedWithNote.getRequestType() %> request</span>
            <% if (latestDeclinedWithNote.getResponseDate() != null) { %>
            &nbsp;·&nbsp; Responded: <%= latestDeclinedWithNote.getResponseDate().toString().substring(0,16) %>
            <% } %>
        </div>
        <div class="notif-reason">
            <i class="fas fa-comment-dots me-2" style="color:#e74c3c;"></i><%= latestDeclinedWithNote.getAdminNote() %>
        </div>
    </div>
    <% } %>

    <%-- Quick Actions --%>
    <div class="quick-actions">
        <a href="<%= ctx %>/student/searchBooks" class="qa-btn qa-search">
            <i class="fas fa-search"></i> Search Books
        </a>
        <a href="<%= ctx %>/student/requestBook" class="qa-btn qa-request">
            <i class="fas fa-paper-plane"></i> Request / Return a Book
        </a>
    </div>

    <%-- Currently Borrowed Books --%>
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
            <div class="book-date">Borrowed: <%= rec.getBorrowDate().toString().substring(0,10) %></div>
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

    <%-- Request History (last 5) --%>
    <div class="section-title">
        <i class="fas fa-history" style="color:#9b59b6;"></i>
        Recent Request History
        <span style="background:rgba(155,89,182,0.15); border-radius:20px; padding:2px 10px;
                     font-size:0.78rem; color:#9b59b6; border:1px solid rgba(155,89,182,0.3);">
            Last 5
        </span>
    </div>

    <div class="req-table-card">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Book</th>
                <th>Type</th>
                <th>Requested On</th>
                <th>Status</th>
                <th>Admin Message</th>
            </tr>
            </thead>
            <tbody>
            <% if (myRequests != null && !myRequests.isEmpty()) {
                int count = 0;
                for (BookRequest r : myRequests) {
                    if (count >= 5) break;
                    count++;
                    boolean rowDeclined = "declined".equals(r.getStatus());
            %>
            <tr style="<%= rowDeclined ? "background:rgba(231,76,60,0.04);" : "" %>">
                <td style="color:rgba(255,255,255,0.3);"><%= count %></td>
                <td style="font-weight:600;">
                    <i class="fas fa-book me-2" style="color:rgba(52,152,219,0.4);"></i>
                    <%= r.getBookTitle() %>
                </td>
                <td>
                    <% if ("return".equals(r.getRequestType())) { %>
                    <span class="type-return"><i class="fas fa-undo me-1"></i>Return</span>
                    <% } else { %>
                    <span class="type-borrow"><i class="fas fa-paper-plane me-1"></i>Borrow</span>
                    <% } %>
                </td>
                <td style="color:rgba(255,255,255,0.5); font-size:0.82rem;">
                    <%= r.getRequestDate() != null ? r.getRequestDate().toString().substring(0,16) : "-" %>
                </td>
                <td>
                    <% if ("pending".equals(r.getStatus())) { %>
                    <span class="status-pending"><i class="fas fa-clock me-1"></i>Pending</span>
                    <% } else if ("accepted".equals(r.getStatus())) { %>
                    <span class="status-accepted"><i class="fas fa-check me-1"></i>Accepted</span>
                    <% } else { %>
                    <span class="status-declined"><i class="fas fa-times me-1"></i>Declined</span>
                    <% } %>
                </td>
                <td>
                    <% if (r.getAdminNote() != null && !r.getAdminNote().isEmpty()) { %>
                    <span class="admin-note-cell">
                        <i class="fas fa-comment-dots me-1"></i><%= r.getAdminNote() %>
                    </span>
                    <% } else { %>
                    <span style="color:rgba(255,255,255,0.2); font-size:0.82rem;">—</span>
                    <% } %>
                </td>
            </tr>
            <% } } else { %>
            <tr>
                <td colspan="6" style="text-align:center; padding:28px; color:rgba(255,255,255,0.3);">
                    No requests yet.
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

</div>
</body>
</html>
