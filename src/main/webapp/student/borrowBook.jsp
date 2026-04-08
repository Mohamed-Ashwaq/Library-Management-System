<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.BookRequest" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<BookRequest> requests =
            (List<BookRequest>) request.getAttribute("requests");
    int pendingCount = request.getAttribute("pendingCount") != null
            ? (Integer) request.getAttribute("pendingCount") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Book Requests - Admin</title>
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

        .request-card { background:#16213e; border-radius:14px; padding:20px; border:1px solid rgba(255,255,255,0.06); margin-bottom:16px; }
        .request-card.pending  { border-left:4px solid #f39c12; }
        .request-card.accepted { border-left:4px solid #2ecc71; }
        .request-card.declined { border-left:4px solid #e74c3c; opacity:0.7; }
        .req-header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:14px; flex-wrap:wrap; gap:10px; }
        .req-book-title { font-size:1.05rem; font-weight:700; margin-bottom:2px; }
        .req-book-meta  { font-size:0.8rem; color:rgba(255,255,255,0.4); }
        .req-student { display:flex; align-items:center; gap:10px; margin-bottom:14px; }
        .req-avatar { width:38px; height:38px; border-radius:50%; background:linear-gradient(135deg,#3498db,#9b59b6); display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.9rem; flex-shrink:0; color:white; }
        .req-student-name { font-weight:600; font-size:0.92rem; }
        .req-student-sub  { font-size:0.78rem; color:rgba(255,255,255,0.4); }

        .eligibility-row { display:flex; gap:8px; flex-wrap:wrap; margin-bottom:14px; }
        .elig-tag { border-radius:20px; padding:3px 12px; font-size:0.75rem; display:inline-flex; align-items:center; gap:5px; }
        .elig-ok   { background:rgba(46,204,113,0.12); color:#2ecc71; border:1px solid rgba(46,204,113,0.3); }
        .elig-warn { background:rgba(243,156,18,0.12); color:#f39c12; border:1px solid rgba(243,156,18,0.3); }
        .elig-bad  { background:rgba(231,76,60,0.12); color:#e74c3c; border:1px solid rgba(231,76,60,0.3); }

        .due-panel { border-radius:12px; padding:14px 18px; margin-bottom:14px; display:grid; grid-template-columns:repeat(auto-fit, minmax(140px, 1fr)); gap:12px; }
        .due-panel.on-time { background:rgba(46,204,113,0.07); border:1px solid rgba(46,204,113,0.25); }
        .due-panel.overdue { background:rgba(231,76,60,0.08); border:1px solid rgba(231,76,60,0.35); }
        .due-stat { text-align:center; }
        .due-stat-val { font-size:1.5rem; font-weight:800; line-height:1; margin-bottom:3px; }
        .due-stat-lbl { font-size:0.72rem; color:rgba(255,255,255,0.45); text-transform:uppercase; letter-spacing:0.5px; }
        .due-panel.on-time .due-stat-val { color:#2ecc71; }
        .due-panel.overdue .due-stat-val { color:#e74c3c; }
        .due-stat-val.neutral { color:#f39c12 !important; }

        .suggestion-box { border-radius:10px; padding:12px 16px; margin-bottom:14px; font-size:0.85rem; display:flex; align-items:flex-start; gap:10px; }
        .suggestion-box.suggest-accept { background:rgba(46,204,113,0.1); border:1px solid rgba(46,204,113,0.3); color:#2ecc71; }
        .suggestion-box.suggest-decline { background:rgba(231,76,60,0.1); border:1px solid rgba(231,76,60,0.3); color:#e74c3c; }
        .suggestion-box i { margin-top:2px; flex-shrink:0; }

        .status-pending  { background:rgba(243,156,18,0.15); color:#f39c12; border-radius:20px; padding:4px 14px; font-size:0.78rem; border:1px solid rgba(243,156,18,0.3); }
        .status-accepted { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:4px 14px; font-size:0.78rem; border:1px solid rgba(46,204,113,0.3); }
        .status-declined { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:4px 14px; font-size:0.78rem; border:1px solid rgba(231,76,60,0.3); }

        .btn-accept { background:linear-gradient(135deg,#2ecc71,#27ae60); border:none; border-radius:8px; padding:9px 20px; color:white; font-size:0.82rem; font-weight:700; cursor:pointer; transition:all 0.2s; }
        .btn-accept:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(46,204,113,0.4); }
        .btn-decline { background:rgba(231,76,60,0.12); border:1px solid rgba(231,76,60,0.3); border-radius:8px; padding:9px 20px; color:#e74c3c; font-size:0.82rem; font-weight:700; cursor:pointer; transition:all 0.2s; }
        .btn-decline:hover { background:rgba(231,76,60,0.22); }

        /* Auto-decline button: solid red, no popup */
        .btn-decline-auto { background:linear-gradient(135deg,#e74c3c,#c0392b); border:none; border-radius:8px; padding:9px 20px; color:white; font-size:0.82rem; font-weight:700; cursor:pointer; transition:all 0.2s; }
        .btn-decline-auto:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(231,76,60,0.4); }

        .alert-success-custom { background:rgba(46,204,113,0.12); border:1px solid rgba(46,204,113,0.3); color:#2ecc71; border-radius:12px; padding:14px 18px; margin-bottom:20px; }
        .alert-error-custom   { background:rgba(231,76,60,0.12); border:1px solid rgba(231,76,60,0.3); color:#e74c3c; border-radius:12px; padding:14px 18px; margin-bottom:20px; }

        /* Manual decline popup (only when suggestion=accept but admin wants to decline) */
        .popup-overlay { display:none; position:fixed; top:0; left:0; right:0; bottom:0; background:rgba(0,0,0,0.75); z-index:9999; align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .popup-overlay.show { display:flex; }
        .popup-box { background:#16213e; border-radius:20px; padding:30px; max-width:460px; width:92%; border:1px solid rgba(255,255,255,0.1); animation:popIn 0.25s ease; }
        @keyframes popIn { from { transform:scale(0.85); opacity:0; } to { transform:scale(1); opacity:1; } }
        .popup-box h4 { font-weight:700; margin-bottom:8px; }
        .popup-box p  { color:rgba(255,255,255,0.5); font-size:0.88rem; margin-bottom:14px; }
        .popup-textarea { background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.1); color:white; border-radius:10px; padding:12px; width:100%; resize:vertical; margin-bottom:16px; font-family:'Segoe UI',sans-serif; font-size:0.88rem; min-height:100px; }
        .popup-textarea:focus { outline:none; border-color:#e94560; }
        .btn-popup-decline { background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:10px; padding:10px 24px; color:white; font-weight:700; cursor:pointer; font-size:0.9rem; }
        .btn-popup-cancel  { background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.1); border-radius:10px; padding:10px 24px; color:rgba(255,255,255,0.6); font-weight:600; cursor:pointer; font-size:0.9rem; margin-right:10px; }

        /* Override warning box shown inside popup when admin overrides suggestion */
        .override-warning { background:rgba(243,156,18,0.1); border:1px solid rgba(243,156,18,0.35); border-radius:8px; padding:10px 14px; font-size:0.8rem; color:#f39c12; margin-bottom:12px; }

        .tab-bar { display:flex; gap:8px; margin-bottom:24px; }
        .tab-btn { padding:8px 20px; border-radius:10px; border:1px solid rgba(255,255,255,0.1); background:transparent; color:rgba(255,255,255,0.5); cursor:pointer; font-size:0.85rem; font-weight:600; transition:all 0.2s; }
        .tab-btn.active { background:rgba(233,69,96,0.15); border-color:rgba(233,69,96,0.4); color:#e94560; }
        .tab-content { display:none; }
        .tab-content.active { display:block; }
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
        <a href="<%= ctx %>/admin/registerMember" class="nav-link-custom">
            <i class="fas fa-user-plus"></i> Register Member
        </a>
        <a href="<%= ctx %>/admin/addBook" class="nav-link-custom">
            <i class="fas fa-plus-circle"></i> Add / Delete Book
        </a>
        <a href="<%= ctx %>/admin/bookRequests" class="nav-link-custom active">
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
        <i class="fas fa-bell me-2" style="color:#f39c12;"></i>Book Requests
        <% if (pendingCount > 0) { %>
        <span style="background:#e94560; border-radius:20px; padding:3px 12px; font-size:0.85rem; margin-left:8px;">
            <%= pendingCount %> pending
        </span>
        <% } %>
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:24px;">Review and respond to student book requests</p>

    <% if (request.getAttribute("message") != null) { %>
    <div class="alert-success-custom"><i class="fas fa-check-circle me-2"></i><%= request.getAttribute("message") %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error-custom"><i class="fas fa-exclamation-circle me-2"></i><%= request.getAttribute("error") %></div>
    <% } %>

    <div class="tab-bar">
        <button class="tab-btn active" onclick="switchTab(event,'pending')">
            <i class="fas fa-clock me-1"></i>Pending<% if (pendingCount > 0) { %> (<%= pendingCount %>)<% } %>
        </button>
        <button class="tab-btn" onclick="switchTab(event,'all')">
            <i class="fas fa-list me-1"></i>All Requests
        </button>
    </div>

    <!-- ═══════════════ PENDING TAB ═══════════════ -->
    <div id="tab-pending" class="tab-content active">
        <%
            boolean hasPending = false;
            if (requests != null) {
                for (BookRequest r : requests) {
                    if (!"pending".equals(r.getStatus())) continue;
                    hasPending = true;
                    String initials = r.getFullName() != null && !r.getFullName().isEmpty()
                            ? String.valueOf(r.getFullName().charAt(0)).toUpperCase() : "?";
                    boolean isReturn  = "return".equalsIgnoreCase(r.getRequestType());
                    boolean eligible  = r.isEligible();
                    boolean overdue   = isReturn && r.isOverdue();
                    long daysKept     = r.getDaysKept();
                    long daysLeft     = r.getDaysRemaining();
                    double fine       = r.getCurrentFine();

                    // Suggestion: for return requests, overdue = suggest decline; on-time = suggest accept
                    //             for borrow requests, eligible = suggest accept; else suggest decline
                    boolean suggestDecline = overdue || (!isReturn && !eligible);

                    // Auto-decline note (used when overdue return — sent automatically, no popup)
                    String autoDeclineNote = overdue
                            ? "⚠️ Return request declined — your book is overdue.\n" +
                            "📅 Days kept: " + daysKept + " days (limit: 14 days)\n" +
                            "🔴 Overdue by: " + (daysKept - 14) + " day(s)\n" +
                            "💰 Fine due: Rs." + String.format("%.0f", fine) +
                            " (Rs.5 × " + (daysKept - 14) + " overdue days)\n" +
                            "Please clear your fine at the library counter, then submit a new return request."
                            : "";
        %>
        <div class="request-card pending">

            <!-- Header -->
            <div class="req-header">
                <div>
                    <div class="req-book-title">
                        <i class="fas fa-<%= isReturn ? "undo-alt" : "book" %> me-2"
                           style="color:rgba(52,152,219,0.7);"></i><%= r.getBookTitle() %>
                    </div>
                    <div class="req-book-meta">
                        <%= r.getBookAuthor() %> &nbsp;·&nbsp;
                        <span style="color:#3498db;"><%= r.getBookGenre() %></span>
                        &nbsp;·&nbsp;
                        <span style="color:<%= isReturn ? "#9b59b6" : "#2ecc71" %>; font-weight:600;">
                            <%= isReturn ? "RETURN REQUEST" : "BORROW REQUEST" %>
                        </span>
                    </div>
                </div>
                <span class="status-pending"><i class="fas fa-clock me-1"></i>Pending</span>
            </div>

            <!-- Student info -->
            <div class="req-student">
                <div class="req-avatar"><%= initials %></div>
                <div>
                    <div class="req-student-name"><%= r.getFullName() %></div>
                    <div class="req-student-sub">
                        @<%= r.getUsername() %> &nbsp;·&nbsp;
                        Requested: <%= r.getRequestDate() != null ? r.getRequestDate().toString().substring(0,16) : "-" %>
                    </div>
                </div>
            </div>

            <!-- DUE INFO PANEL (return requests only) -->
            <% if (isReturn && daysKept > 0) { %>
            <div class="due-panel <%= overdue ? "overdue" : "on-time" %>">
                <div class="due-stat">
                    <div class="due-stat-val neutral"><%= daysKept %></div>
                    <div class="due-stat-lbl">Days Kept</div>
                </div>
                <div class="due-stat">
                    <div class="due-stat-val">14</div>
                    <div class="due-stat-lbl">Day Limit</div>
                </div>
                <div class="due-stat">
                    <% if (overdue) { %>
                    <div class="due-stat-val"><%= daysKept - 14 %> days</div>
                    <div class="due-stat-lbl">Overdue By</div>
                    <% } else { %>
                    <div class="due-stat-val"><%= daysLeft %> days</div>
                    <div class="due-stat-lbl">Days Left</div>
                    <% } %>
                </div>
                <div class="due-stat">
                    <div class="due-stat-val">Rs.<%= String.format("%.0f", fine) %></div>
                    <div class="due-stat-lbl">Fine Due</div>
                </div>
            </div>

            <!-- Smart suggestion -->
            <% if (overdue) { %>
            <div class="suggestion-box suggest-decline">
                <i class="fas fa-exclamation-triangle"></i>
                <div>
                    <strong>Suggested: Decline</strong> — Book is overdue by <%= daysKept - 14 %> day(s).
                    Student owes <strong>Rs.<%= String.format("%.0f", fine) %></strong> in fines
                    (Rs.5 × <%= daysKept - 14 %> days).
                    <br><small style="opacity:0.75;">Clicking "Decline" will automatically notify the student with full fine details.</small>
                </div>
            </div>
            <% } else { %>
            <div class="suggestion-box suggest-accept">
                <i class="fas fa-check-circle"></i>
                <div>
                    <strong>Suggested: Accept</strong> — Book is within the 14-day limit
                    (<%= daysLeft %> day(s) remaining). No fine applies. Safe to accept the return.
                </div>
            </div>
            <% } %>
            <% } /* end isReturn with daysKept */ %>

            <!-- Eligibility tags (borrow requests) -->
            <% if (!isReturn) { %>
            <div class="eligibility-row">
                <span class="elig-tag <%= r.getActiveBorrowCount() < 3 ? "elig-ok" : "elig-bad" %>">
                    <i class="fas fa-book"></i> Borrowed: <%= r.getActiveBorrowCount() %>/3
                </span>
                <span class="elig-tag <%= r.getUnpaidFine() <= 0 ? "elig-ok" : "elig-bad" %>">
                    <i class="fas fa-coins"></i>
                    Fine: <%= r.getUnpaidFine() > 0 ? "Rs." + String.format("%.0f",r.getUnpaidFine()) : "None" %>
                </span>
                <span class="elig-tag <%= r.getBookAvailable() > 0 ? "elig-ok" : "elig-bad" %>">
                    <i class="fas fa-check-circle"></i>
                    Book: <%= r.getBookAvailable() > 0 ? r.getBookAvailable() + " available" : "Not available" %>
                </span>
                <span class="elig-tag <%= eligible ? "elig-ok" : "elig-bad" %>">
                    <i class="fas fa-<%= eligible ? "check" : "times" %>"></i>
                    <%= eligible ? "Eligible" : "Not Eligible: " + r.getIneligibleReason() %>
                </span>
            </div>

            <!-- Suggestion box for borrow requests -->
            <% if (!eligible) { %>
            <div class="suggestion-box suggest-decline">
                <i class="fas fa-exclamation-triangle"></i>
                <div>
                    <strong>Suggested: Decline</strong> — <%= r.getIneligibleReason() %>.
                    <br><small style="opacity:0.75;">Clicking "Decline" will open a message box — you can add a reason to inform the student.</small>
                </div>
            </div>
            <% } else { %>
            <div class="suggestion-box suggest-accept">
                <i class="fas fa-check-circle"></i>
                <div>
                    <strong>Suggested: Accept</strong> — Student is eligible. Book is available.
                </div>
            </div>
            <% } %>
            <% } %>

            <!-- ═══ ACTION BUTTONS ═══ -->
            <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; margin-top:4px;">

                <%-- ACCEPT button --%>
                <% if (isReturn) { %>
                <% if (!overdue) { %>
                <form action="<%= ctx %>/admin/bookRequests" method="post"
                      onsubmit="return confirm('Accept this return? Book will be marked as returned.');">
                    <input type="hidden" name="action"    value="accept">
                    <input type="hidden" name="requestId" value="<%= r.getId() %>">
                    <button type="submit" class="btn-accept">
                        <i class="fas fa-check me-1"></i>Accept Return
                    </button>
                </form>
                <% } else { %>
                <button class="btn-accept" disabled
                        style="opacity:0.3; cursor:not-allowed; background:linear-gradient(135deg,#555,#444);">
                    <i class="fas fa-ban me-1"></i>Accept (Blocked — Overdue)
                </button>
                <% } %>
                <% } else if (eligible) { %>
                <form action="<%= ctx %>/admin/bookRequests" method="post"
                      onsubmit="return confirm('Accept and issue this book to the student?');">
                    <input type="hidden" name="action"    value="accept">
                    <input type="hidden" name="requestId" value="<%= r.getId() %>">
                    <button type="submit" class="btn-accept">
                        <i class="fas fa-check me-1"></i>Accept &amp; Issue Book
                    </button>
                </form>
                <% } else { %>
                <button class="btn-accept" disabled
                        style="opacity:0.3; cursor:not-allowed; background:linear-gradient(135deg,#555,#444);">
                    <i class="fas fa-ban me-1"></i>Accept (Not Eligible)
                </button>
                <% } %>

                <%--
                    DECLINE BUTTON LOGIC:
                    Case 1 — Suggestion is DECLINE (overdue return OR ineligible borrow):
                              → Auto-decline form (no popup). Note is pre-built and sent automatically.
                    Case 2 — Suggestion is ACCEPT but admin clicks Decline:
                              → Popup appears asking admin to type a manual reason (required).
                --%>
                <% if (suggestDecline) { %>
                <%-- Case 1: Auto-decline — note is sent automatically, no popup --%>
                <%
                    String autoNote = overdue ? autoDeclineNote
                            : "Request declined: " + r.getIneligibleReason() + ". Please resolve this issue and try again.";
                    String safeNote = autoNote.replace("\"", "&quot;").replace("<", "&lt;");
                %>
                <form action="<%= ctx %>/admin/bookRequests" method="post"
                      onsubmit="return confirm('Decline and automatically notify the student with the reason?');">
                    <input type="hidden" name="action"    value="decline">
                    <input type="hidden" name="requestId" value="<%= r.getId() %>">
                    <input type="hidden" name="adminNote" value="<%= safeNote %>">
                    <button type="submit" class="btn-decline-auto">
                        <i class="fas fa-times me-1"></i>Decline &amp; Notify Student
                    </button>
                </form>
                <% } else { %>
                <%-- Case 2: Suggestion was Accept but admin wants to decline — popup needed for reason --%>
                <button class="btn-decline"
                        onclick="showManualDeclinePopup(
                            <%= r.getId() %>,
                                '<%= r.getBookTitle().replace("'","\\'") %>',
                                '<%= r.getFullName().replace("'","\\'") %>'
                                )">
                    <i class="fas fa-times me-1"></i>Decline (Override)
                </button>
                <% } %>

            </div>
        </div>
        <%  } /* end for */
        } /* end if requests != null */
            if (!hasPending) { %>
        <div style="text-align:center; padding:50px 20px; color:rgba(255,255,255,0.3);">
            <i class="fas fa-check-circle" style="font-size:3rem; color:rgba(46,204,113,0.3); display:block; margin-bottom:12px;"></i>
            No pending requests — all caught up!
        </div>
        <% } %>
    </div>

    <!-- ═══════════════ ALL REQUESTS TAB ═══════════════ -->
    <div id="tab-all" class="tab-content">
        <% if (requests != null && !requests.isEmpty()) {
            for (BookRequest r : requests) {
                String initials = r.getFullName() != null && !r.getFullName().isEmpty()
                        ? String.valueOf(r.getFullName().charAt(0)).toUpperCase() : "?";
                boolean isReturn = "return".equalsIgnoreCase(r.getRequestType());
        %>
        <div class="request-card <%= r.getStatus() %>">
            <div class="req-header">
                <div>
                    <div class="req-book-title">
                        <i class="fas fa-<%= isReturn ? "undo-alt" : "book" %> me-2"
                           style="color:rgba(52,152,219,0.5);"></i><%= r.getBookTitle() %>
                    </div>
                    <div class="req-book-meta">
                        <%= r.getBookAuthor() %> &nbsp;·&nbsp;
                        <span style="color:#3498db;"><%= r.getBookGenre() %></span>
                        &nbsp;·&nbsp;
                        <span style="color:<%= isReturn ? "#9b59b6" : "#2ecc71" %>; font-weight:600;">
                            <%= isReturn ? "RETURN" : "BORROW" %>
                        </span>
                        &nbsp;·&nbsp;
                        <%= r.getRequestDate() != null ? r.getRequestDate().toString().substring(0,16) : "-" %>
                    </div>
                </div>
                <% if ("pending".equals(r.getStatus())) { %>
                <span class="status-pending"><i class="fas fa-clock me-1"></i>Pending</span>
                <% } else if ("accepted".equals(r.getStatus())) { %>
                <span class="status-accepted"><i class="fas fa-check me-1"></i>Accepted</span>
                <% } else { %>
                <span class="status-declined"><i class="fas fa-times me-1"></i>Declined</span>
                <% } %>
            </div>
            <div class="req-student">
                <div class="req-avatar"><%= initials %></div>
                <div>
                    <div class="req-student-name"><%= r.getFullName() %></div>
                    <div class="req-student-sub">@<%= r.getUsername() %></div>
                </div>
            </div>
            <% if (r.getAdminNote() != null && !r.getAdminNote().isEmpty()) { %>
            <div style="background:rgba(231,76,60,0.07); border:1px solid rgba(231,76,60,0.2);
                        border-radius:8px; padding:10px 14px; font-size:0.82rem;
                        color:rgba(255,255,255,0.55); margin-top:8px; white-space:pre-line;">
                <i class="fas fa-comment-alt me-1" style="color:#e74c3c;"></i>
                <%= r.getAdminNote() %>
            </div>
            <% } %>
        </div>
        <% } } else { %>
        <div style="text-align:center; padding:40px; color:rgba(255,255,255,0.3);">No requests found.</div>
        <% } %>
    </div>
</div>

<!-- ═══ MANUAL DECLINE POPUP (only for overriding an Accept suggestion) ═══ -->
<div class="popup-overlay" id="manualDeclinePopup">
    <div class="popup-box">
        <h4 style="color:#e94560;"><i class="fas fa-times-circle me-2"></i>Decline Request</h4>
        <p id="manualDeclineMsg"></p>
        <div class="override-warning">
            <i class="fas fa-exclamation-triangle me-1"></i>
            <strong>You are overriding the Accept suggestion.</strong>
            Please provide a clear reason — the student will receive this message on their dashboard.
        </div>
        <form id="manualDeclineForm" action="<%= ctx %>/admin/bookRequests" method="post">
            <input type="hidden" name="action"    value="decline">
            <input type="hidden" name="requestId" id="manualDeclineRequestId">
            <label style="font-size:0.82rem; color:rgba(255,255,255,0.5); margin-bottom:6px; display:block;">
                Reason for declining <span style="color:#e94560;">*</span>
                <span style="color:rgba(255,255,255,0.3);"> (required — shown to student)</span>
            </label>
            <textarea name="adminNote" id="manualDeclineNoteArea" class="popup-textarea"
                      rows="4"
                      placeholder="e.g. Book is reserved for another student. Please try again next week."
                      required></textarea>
            <div style="display:flex; justify-content:flex-end; gap:10px;">
                <button type="button" class="btn-popup-cancel"
                        onclick="closePopup('manualDeclinePopup')">Cancel</button>
                <button type="submit" class="btn-popup-decline"
                        onclick="return validateManualNote()">
                    <i class="fas fa-times me-1"></i>Decline &amp; Notify Student
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    function switchTab(e, tab) {
        document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
        document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
        document.getElementById('tab-' + tab).classList.add('active');
        e.currentTarget.classList.add('active');
    }

    // Only called when admin overrides an Accept suggestion
    function showManualDeclinePopup(requestId, bookTitle, studentName) {
        document.getElementById('manualDeclineRequestId').value = requestId;
        document.getElementById('manualDeclineMsg').innerHTML =
            `Declining <strong>${bookTitle}</strong> requested by <strong>${studentName}</strong>.`;
        document.getElementById('manualDeclineNoteArea').value = '';
        document.getElementById('manualDeclinePopup').classList.add('show');
    }

    function validateManualNote() {
        const note = document.getElementById('manualDeclineNoteArea').value.trim();
        if (!note) {
            alert('Please enter a reason — the student needs to know why their request was declined.');
            return false;
        }
        return true;
    }

    function closePopup(id) {
        document.getElementById(id).classList.remove('show');
    }

    document.querySelectorAll('.popup-overlay').forEach(o => {
        o.addEventListener('click', e => { if (e.target === o) o.classList.remove('show'); });
    });
</script>
</body>
</html>
