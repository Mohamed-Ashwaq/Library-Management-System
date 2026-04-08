<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.Book" %>
<%@ page import="com.library.model.BorrowRecord" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"student".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<Book> books = (List<Book>) request.getAttribute("books");
    List<BorrowRecord> borrowsForReturn =
            (List<BorrowRecord>) request.getAttribute("borrowsForReturn");
    int activeBorrowCount = request.getAttribute("activeBorrowCount") != null
            ? (Integer) request.getAttribute("activeBorrowCount") : 0;
    boolean hasUnpaidFines = request.getAttribute("hasUnpaidFines") != null
            && (Boolean) request.getAttribute("hasUnpaidFines");
    double totalUnpaidFine = request.getAttribute("totalUnpaidFine") != null
            ? (Double) request.getAttribute("totalUnpaidFine") : 0.0;
    int pendingRequests = request.getAttribute("pendingRequests") != null
            ? (Integer) request.getAttribute("pendingRequests") : 0;
    int remaining = 3 - activeBorrowCount;
    boolean isBlocked = hasUnpaidFines || remaining <= 0 || pendingRequests >= 3;

    String blockError = (String) request.getAttribute("blockError");
    boolean isLimitExceeded   = "LIMIT_EXCEEDED".equals(blockError);
    boolean isFinePending     = blockError != null && blockError.startsWith("FINE_PENDING:");
    boolean isRequestLimitHit = blockError != null && blockError.startsWith("REQUEST_LIMIT:");
    String  pendingFineAmt    = isFinePending ? blockError.split(":")[1] : "0";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Request Book - LibraryMS</title>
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
        .btn-logout { display:block; background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:12px; padding:14px; color:white; font-weight:700; text-align:center; text-decoration:none; margin:0 16px 20px; }
        .btn-logout:hover { color:white; }

        /* Status Bar */
        .status-bar { display:flex; gap:12px; margin-bottom:20px; flex-wrap:wrap; }
        .status-card { background:#0d1b2a; border-radius:12px; padding:14px 18px; border:1px solid rgba(255,255,255,0.06); flex:1; min-width:110px; }
        .status-card .s-val { font-size:1.5rem; font-weight:800; }
        .status-card .s-lbl { font-size:0.73rem; color:rgba(255,255,255,0.4); margin-top:2px; }
        .s-safe { color:#2ecc71; } .s-warn { color:#f39c12; } .s-danger { color:#e74c3c; }

        /* Currently Borrowed Section */
        .borrowed-section { background:#0d1b2a; border-radius:16px; border:1px solid rgba(52,152,219,0.2); padding:20px; margin-bottom:24px; }
        .borrowed-section-title { font-weight:700; font-size:1rem; color:rgba(255,255,255,0.8); margin-bottom:14px; display:flex; align-items:center; gap:8px; }
        .borrow-item { background:rgba(255,255,255,0.03); border-radius:12px; padding:14px 16px; border:1px solid rgba(255,255,255,0.06); display:flex; align-items:center; justify-content:space-between; margin-bottom:10px; flex-wrap:wrap; gap:10px; }
        .borrow-item:last-child { margin-bottom:0; }
        .borrow-item-left { display:flex; align-items:center; gap:12px; }
        .borrow-book-icon { width:40px; height:40px; border-radius:10px; background:linear-gradient(135deg,#3498db,#2980b9); display:flex; align-items:center; justify-content:center; font-size:1rem; flex-shrink:0; }
        .borrow-book-title { font-weight:700; font-size:0.9rem; color:white; margin-bottom:2px; }
        .borrow-book-date  { font-size:0.75rem; color:rgba(255,255,255,0.4); }
        .borrow-right { display:flex; align-items:center; gap:10px; flex-wrap:wrap; }
        .days-safe    { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:4px 12px; font-size:0.78rem; border:1px solid rgba(46,204,113,0.3); font-weight:600; }
        .days-warn    { background:rgba(243,156,18,0.15); color:#f39c12; border-radius:20px; padding:4px 12px; font-size:0.78rem; border:1px solid rgba(243,156,18,0.3); font-weight:600; }
        .days-danger  { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:4px 12px; font-size:0.78rem; border:1px solid rgba(231,76,60,0.3); font-weight:600; animation:pulse 1.5s infinite; }
        .days-overdue { background:rgba(139,0,0,0.2); color:#ff4444; border-radius:20px; padding:4px 12px; font-size:0.78rem; border:1px solid rgba(255,68,68,0.4); font-weight:700; animation:pulse 1s infinite; }
        @keyframes pulse { 0%,100%{opacity:1;} 50%{opacity:0.6;} }
        .fine-tag { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:4px 10px; font-size:0.75rem; border:1px solid rgba(231,76,60,0.3); }
        .return-info { background:rgba(52,152,219,0.08); border:1px solid rgba(52,152,219,0.2); border-radius:12px; padding:14px 18px; margin-bottom:20px; font-size:0.88rem; color:rgba(255,255,255,0.6); display:flex; align-items:center; gap:12px; }
        .return-info i { color:#3498db; font-size:1.2rem; flex-shrink:0; }
        .btn-return-req { background:linear-gradient(135deg,#2ecc71,#27ae60); border:none; border-radius:8px; padding:8px 16px; color:white; font-size:0.82rem; font-weight:700; cursor:pointer; transition:all 0.2s; white-space:nowrap; }
        .btn-return-req:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(46,204,113,0.4); }
        .btn-confirm-green { background:linear-gradient(135deg,#2ecc71,#27ae60); border:none; border-radius:10px; padding:10px 22px; color:white; font-weight:700; cursor:pointer; font-size:0.9rem; }

        /* Block Alerts */
        .alert-block { border-radius:14px; padding:14px 18px; margin-bottom:14px; display:flex; align-items:flex-start; gap:12px; }
        .alert-block.fine  { background:rgba(243,156,18,0.1); border:1px solid rgba(243,156,18,0.3); }
        .alert-block.limit { background:rgba(231,76,60,0.1); border:1px solid rgba(231,76,60,0.3); }
        .alert-block.req   { background:rgba(155,89,182,0.1); border:1px solid rgba(155,89,182,0.3); }
        .alert-block .b-icon { font-size:1.5rem; margin-top:2px; }
        .alert-block.fine  .b-icon { color:#f39c12; }
        .alert-block.limit .b-icon { color:#e74c3c; }
        .alert-block.req   .b-icon { color:#9b59b6; }
        .alert-block h6 { margin:0 0 3px; font-weight:700; font-size:0.92rem; }
        .alert-block p  { margin:0; font-size:0.83rem; color:rgba(255,255,255,0.5); }
        .alert-success { background:rgba(46,204,113,0.12); border:1px solid rgba(46,204,113,0.3); color:#2ecc71; border-radius:12px; padding:12px 16px; margin-bottom:14px; font-size:0.88rem; }
        .alert-error   { background:rgba(231,76,60,0.12); border:1px solid rgba(231,76,60,0.3); color:#e74c3c; border-radius:12px; padding:12px 16px; margin-bottom:14px; font-size:0.88rem; }

        /* Search Box */
        .search-wrapper { position:relative; margin-bottom:16px; }
        .search-input-box { background:#0d1b2a; border-radius:12px; padding:13px 18px; border:1px solid rgba(255,255,255,0.08); display:flex; gap:12px; align-items:center; }
        .search-input-box input { flex:1; background:transparent; border:none; color:white; font-size:0.9rem; outline:none; }
        .search-input-box input::placeholder { color:rgba(255,255,255,0.3); }
        .search-input-box .si { color:rgba(255,255,255,0.3); }
        .clear-btn { background:none; border:none; color:rgba(255,255,255,0.3); cursor:pointer; padding:0; display:none; }
        .clear-btn:hover { color:#e74c3c; }
        .suggest-box { position:absolute; top:100%; left:0; right:0; background:#0d1b2a; border:1px solid rgba(155,89,182,0.3); border-radius:12px; margin-top:4px; max-height:260px; overflow-y:auto; z-index:999; display:none; box-shadow:0 12px 30px rgba(0,0,0,0.5); }
        .s-item { padding:10px 16px; cursor:pointer; border-bottom:1px solid rgba(255,255,255,0.04); display:flex; align-items:center; gap:10px; transition:background 0.15s; }
        .s-item:hover { background:rgba(155,89,182,0.1); }
        .s-item .st { font-weight:600; font-size:0.87rem; color:white; }
        .s-item .sm { font-size:0.74rem; color:rgba(255,255,255,0.4); margin-top:1px; }
        .hl { color:#9b59b6; }
        .search-stats { font-size:0.83rem; color:rgba(255,255,255,0.4); margin-bottom:12px; }
        .search-stats span { color:#9b59b6; font-weight:600; }

        /* Book Grid */
        .book-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(210px,1fr)); gap:14px; margin-bottom:28px; }
        .book-card { background:#0d1b2a; border-radius:12px; padding:16px; border:1px solid rgba(255,255,255,0.06); transition:all 0.2s; }
        .book-card:hover { border-color:rgba(155,89,182,0.3); transform:translateY(-2px); }
        .book-card h6 { font-weight:700; font-size:0.87rem; margin-bottom:4px; color:white; line-height:1.3; }
        .book-card .author { color:rgba(255,255,255,0.4); font-size:0.76rem; margin-bottom:8px; }
        .badge-avail   { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:2px 10px; font-size:0.72rem; border:1px solid rgba(46,204,113,0.3); display:inline-block; margin-bottom:8px; }
        .badge-unavail { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:2px 10px; font-size:0.72rem; display:inline-block; margin-bottom:8px; }
        .btn-request { background:linear-gradient(135deg,#9b59b6,#8e44ad); border:none; border-radius:8px; padding:7px 14px; color:white; font-size:0.8rem; font-weight:600; width:100%; margin-top:6px; cursor:pointer; transition:all 0.2s; }
        .btn-request:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(155,89,182,0.4); }
        .btn-request:disabled { background:rgba(255,255,255,0.08); color:rgba(255,255,255,0.3); cursor:not-allowed; }
        .btn-request.blocked { background:rgba(231,76,60,0.12); color:#e74c3c; border:1px solid rgba(231,76,60,0.3); cursor:not-allowed; }
        .section-divider { font-weight:700; font-size:1rem; margin-bottom:14px; color:rgba(255,255,255,0.7); display:flex; align-items:center; gap:8px; }

        /* Popup */
        .popup-overlay { display:none; position:fixed; top:0; left:0; right:0; bottom:0; background:rgba(0,0,0,0.75); z-index:9999; align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .popup-overlay.show { display:flex; }
        .popup-box { background:#16213e; border-radius:20px; padding:28px; max-width:400px; width:90%; border:1px solid rgba(255,255,255,0.1); text-align:center; animation:popIn 0.25s ease; }
        @keyframes popIn { from{transform:scale(0.85);opacity:0;} to{transform:scale(1);opacity:1;} }
        .popup-icon { font-size:2.5rem; margin-bottom:12px; }
        .popup-box h4 { font-weight:700; margin-bottom:8px; }
        .popup-box p  { color:rgba(255,255,255,0.5); font-size:0.87rem; margin-bottom:18px; }
        .btn-confirm { background:linear-gradient(135deg,#9b59b6,#8e44ad); border:none; border-radius:10px; padding:10px 22px; color:white; font-weight:700; cursor:pointer; font-size:0.9rem; }
        .btn-cancel  { background:rgba(255,255,255,0.06); border:1px solid rgba(255,255,255,0.1); border-radius:10px; padding:10px 22px; color:rgba(255,255,255,0.6); font-weight:600; cursor:pointer; font-size:0.9rem; margin-right:10px; }
        .btn-block-close { background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:10px; padding:10px 22px; color:white; font-weight:700; cursor:pointer; font-size:0.9rem; }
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
        <a href="<%= ctx %>/student/dashboard"   class="nav-link-custom">
            <i class="fas fa-tachometer-alt"></i> Dashboard
        </a>
        <a href="<%= ctx %>/student/searchBooks" class="nav-link-custom">
            <i class="fas fa-search"></i> Search Books
        </a>
        <a href="<%= ctx %>/student/requestBook" class="nav-link-custom active">
            <i class="fas fa-paper-plane"></i> Request Book
        </a>
    </nav>
    <a href="<%= ctx %>/logout" class="btn-logout">
        <i class="fas fa-sign-out-alt me-2"></i>Logout
    </a>
</div>

<div class="main-content">
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-paper-plane me-2" style="color:#9b59b6;"></i>Request a Book
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:18px;">
        Send a book request to admin. Max 3 pending requests at a time.
    </p>

    <%-- Status Cards --%>
    <div class="status-bar">
        <div class="status-card">
            <div class="s-val <%= remaining == 0 ? "s-danger" : remaining == 1 ? "s-warn" : "s-safe" %>">
                <%= remaining %>
            </div>
            <div class="s-lbl">Borrow Slots Left</div>
        </div>
        <div class="status-card">
            <div class="s-val <%= activeBorrowCount > 0 ? "s-warn" : "s-safe" %>">
                <%= activeBorrowCount %>
            </div>
            <div class="s-lbl">Active Borrows</div>
        </div>
        <div class="status-card">
            <div class="s-val <%= pendingRequests >= 3 ? "s-danger" : pendingRequests > 0 ? "s-warn" : "s-safe" %>">
                <%= pendingRequests %>/3
            </div>
            <div class="s-lbl">Pending Requests</div>
        </div>
        <div class="status-card">
            <div class="s-val <%= hasUnpaidFines ? "s-danger" : "s-safe" %>">
                <%= hasUnpaidFines ? "Rs." + String.format("%.0f", totalUnpaidFine) : "None" %>
            </div>
            <div class="s-lbl">Pending Fine</div>
        </div>
    </div>

    <%-- Currently Borrowed Books --%>
    <% if (borrowsForReturn != null && !borrowsForReturn.isEmpty()) { %>
    <div class="borrowed-section">
        <div class="borrowed-section-title">
            <i class="fas fa-book-open" style="color:#3498db;"></i>
            Your Currently Borrowed Books
            <span style="background:rgba(52,152,219,0.2); border-radius:20px;
                         padding:2px 10px; font-size:0.78rem; color:#3498db; margin-left:4px;">
                <%= activeBorrowCount %>/3 slots used
            </span>
        </div>
        <% for (BorrowRecord rec : borrowsForReturn) {
            long daysBorrowed  = rec.getDaysBorrowed();
            long daysRemaining = 14 - daysBorrowed;
            double currentFine = daysBorrowed > 14 ? (daysBorrowed - 14) * 5.0 : 0.0;
            String dayClass, dayText;
            if (daysRemaining < 0) {
                dayClass = "days-overdue";
                dayText  = "Overdue by " + Math.abs(daysRemaining) + " days!";
            } else if (daysRemaining <= 2) {
                dayClass = "days-danger";
                dayText  = daysRemaining + " day(s) left!";
            } else if (daysRemaining <= 5) {
                dayClass = "days-warn";
                dayText  = daysRemaining + " days left";
            } else {
                dayClass = "days-safe";
                dayText  = daysRemaining + " days left";
            }
        %>
        <div class="borrow-item">
            <div class="borrow-item-left">
                <div class="borrow-book-icon">
                    <i class="fas fa-book" style="color:white;"></i>
                </div>
                <div>
                    <div class="borrow-book-title"><%= rec.getBookTitle() %></div>
                    <div class="borrow-book-date">
                        <i class="fas fa-calendar me-1"></i>
                        Borrowed: <%= rec.getBorrowDate() != null
                            ? rec.getBorrowDate().toString().substring(0,10) : "-" %>
                        &nbsp;·&nbsp; Day <%= daysBorrowed %> of 14
                    </div>
                </div>
            </div>
            <div class="borrow-right">
                <span class="<%= dayClass %>">
                    <% if (daysRemaining < 0) { %>
                        <i class="fas fa-exclamation-triangle me-1"></i>
                    <% } else { %>
                        <i class="fas fa-clock me-1"></i>
                    <% } %>
                    <%= dayText %>
                </span>
                <% if (currentFine > 0) { %>
                <span class="fine-tag">
                    <i class="fas fa-coins me-1"></i>Rs. <%= String.format("%.0f", currentFine) %> fine
                </span>
                <% } %>
                <button class="btn-return-req" type="button"
                        onclick="showReturnConfirm(<%= rec.getId() %>, '<%= rec.getBookTitle().replace("'","\\'") %>')">
                    <i class="fas fa-undo me-1"></i>Request Return
                </button>
            </div>
        </div>
        <% } %>
    </div>
    <div class="return-info">
        <i class="fas fa-undo-alt"></i>
        <div>
            <strong style="color:white;">To return a book:</strong>
            Click "Request Return" above. Admin will verify and process it.
        </div>
    </div>
    <% } %>

    <%-- Block Alerts --%>
    <% if (isFinePending) { %>
    <div class="alert-block fine">
        <div class="b-icon"><i class="fas fa-coins"></i></div>
        <div>
            <h6 style="color:#f39c12;">Unpaid Fine — Requests Blocked</h6>
            <p>Pending fine: <strong style="color:#f39c12;">Rs. <%= pendingFineAmt %></strong>. Clear at library counter first.</p>
        </div>
    </div>
    <% } %>
    <% if (isLimitExceeded) { %>
    <div class="alert-block limit">
        <div class="b-icon"><i class="fas fa-ban"></i></div>
        <div>
            <h6 style="color:#e74c3c;">Borrow Limit Reached — Requests Blocked</h6>
            <p>You have borrowed <strong style="color:#e74c3c;">3/3</strong> books. Return one to free a slot.</p>
        </div>
    </div>
    <% } %>
    <% if (isRequestLimitHit || pendingRequests >= 3) { %>
    <div class="alert-block req">
        <div class="b-icon"><i class="fas fa-paper-plane"></i></div>
        <div>
            <h6 style="color:#9b59b6;">3 Pending Requests — New Requests Blocked</h6>
            <p>You have <strong style="color:#9b59b6;"><%= pendingRequests %></strong> pending requests. Wait for admin to respond before sending more.</p>
        </div>
    </div>
    <% } %>

    <%-- Success / Error --%>
    <% if (request.getAttribute("message") != null) { %>
    <div class="alert-success"><i class="fas fa-check-circle me-2"></i><%= request.getAttribute("message") %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error"><i class="fas fa-exclamation-circle me-2"></i><%= request.getAttribute("error") %></div>
    <% } %>

    <%-- Request a New Book --%>
    <div class="section-divider">
        <i class="fas fa-paper-plane" style="color:#9b59b6;"></i>
        Request a New Book
        <span style="font-size:0.78rem; color:rgba(255,255,255,0.3); font-weight:400; margin-left:4px;">
            (<%= remaining %> slot<%= remaining != 1 ? "s" : "" %> available)
        </span>
    </div>

    <%-- Search Box --%>
    <div class="search-wrapper">
        <div class="search-input-box">
            <i class="fas fa-search si"></i>
            <input type="text" id="reqSearch"
                   placeholder="Search by title, author or genre (type 2 letters)..."
                   autocomplete="off">
            <button class="clear-btn" id="clearReqSearch" type="button">
                <i class="fas fa-times"></i>
            </button>
        </div>
        <div class="suggest-box" id="reqSuggestBox"></div>
    </div>
    <div class="search-stats" id="reqStats">
        Showing <span id="reqCount"><%= books != null ? books.size() : 0 %></span> books
    </div>

    <%-- Book Grid --%>
    <div class="book-grid" id="bookGrid">
        <% if (books != null) { for (Book b : books) { %>
        <div class="book-card req-book-card"
             data-title="<%= b.getTitle().toLowerCase() %>"
             data-author="<%= b.getAuthor().toLowerCase() %>"
             data-genre="<%= b.getGenre().toLowerCase() %>">
            <div style="color:rgba(155,89,182,0.6); font-size:1.2rem; margin-bottom:8px;">
                <i class="fas fa-book"></i>
            </div>
            <h6><%= b.getTitle() %></h6>
            <div class="author"><i class="fas fa-user me-1"></i><%= b.getAuthor() %></div>
            <div style="margin-bottom:8px;">
                <span style="background:rgba(52,152,219,0.1); border:1px solid rgba(52,152,219,0.3);
                             border-radius:20px; padding:2px 8px; font-size:0.7rem; color:#3498db;">
                    <%= b.getGenre() %>
                </span>
            </div>
            <% if (b.getAvailable() > 0) { %>
            <span class="badge-avail"><i class="fas fa-check me-1"></i><%= b.getAvailable() %> Available</span>
            <% } else { %>
            <span class="badge-unavail"><i class="fas fa-times me-1"></i>Not Available</span>
            <% } %>
            <% if (isBlocked) { %>
            <button class="btn-request blocked" type="button"
                    onclick="showBlockPopup(
                            '<%= hasUnpaidFines ? "fine" : pendingRequests >= 3 ? "requestlimit" : "limit" %>',
                            '<%= String.format("%.0f", totalUnpaidFine) %>')">
                <i class="fas fa-lock me-1"></i>
                <%= hasUnpaidFines ? "Fine Pending" : pendingRequests >= 3 ? "Request Limit" : "Borrow Limit" %>
            </button>
            <% } else if (b.getAvailable() <= 0) { %>
            <button class="btn-request" disabled type="button">
                <i class="fas fa-times me-1"></i>Not Available
            </button>
            <% } else { %>
            <button class="btn-request" type="button"
                    onclick="showRequestConfirm(<%= b.getId() %>, '<%= b.getTitle().replace("'","\\'") %>')">
                <i class="fas fa-paper-plane me-1"></i>Send Request
            </button>
            <% } %>
        </div>
        <% } } %>
    </div>

    <%-- Request history moved to Dashboard --%>
    <div style="text-align:center; padding:16px; color:rgba(255,255,255,0.25); font-size:0.82rem;">
        <i class="fas fa-info-circle me-1"></i>
        View your full request history on your
        <a href="<%= ctx %>/student/dashboard" style="color:#9b59b6;">Dashboard</a>.
    </div>
</div>

<%-- Request Confirm Popup --%>
<div class="popup-overlay" id="requestPopup">
    <div class="popup-box">
        <div class="popup-icon" style="color:#9b59b6;"><i class="fas fa-paper-plane"></i></div>
        <h4>Send Book Request?</h4>
        <p id="reqPopupMsg"></p>
        <form id="requestForm" action="<%= ctx %>/student/requestBook" method="post">
            <input type="hidden" name="bookId" id="reqBookId">
            <button type="button" class="btn-cancel" onclick="closePopup('requestPopup')">Cancel</button>
            <button type="submit" class="btn-confirm">
                <i class="fas fa-paper-plane me-1"></i>Send Request
            </button>
        </form>
    </div>
</div>

<%-- Return Confirm Popup --%>
<div class="popup-overlay" id="returnPopup">
    <div class="popup-box">
        <div class="popup-icon" style="color:#2ecc71;"><i class="fas fa-undo"></i></div>
        <h4>Request Return?</h4>
        <p id="retPopupMsg"></p>
        <form action="<%= ctx %>/student/requestBook" method="post">
            <input type="hidden" name="action" value="return">
            <input type="hidden" name="borrowRecordId" id="retBorrowId">
            <button type="button" class="btn-cancel" onclick="closePopup('returnPopup')">Cancel</button>
            <button type="submit" class="btn-confirm-green">
                <i class="fas fa-undo me-1"></i>Confirm Return Request
            </button>
        </form>
    </div>
</div>

<%-- Block Popup --%>
<div class="popup-overlay" id="blockPopup">
    <div class="popup-box">
        <div class="popup-icon" id="blockIcon"></div>
        <h4 id="blockTitle"></h4>
        <p id="blockMsg"></p>
        <button type="button" class="btn-block-close" onclick="closePopup('blockPopup')">
            <i class="fas fa-times me-1"></i>Close
        </button>
    </div>
</div>

<script>
    const reqBooks = [
        <% if (books != null) {
            for (int idx = 0; idx < books.size(); idx++) {
                Book b = books.get(idx); %>
        { title:"<%= b.getTitle().replace("\"","\\\"") %>",
            author:"<%= b.getAuthor().replace("\"","\\\"") %>",
            genre:"<%= b.getGenre().replace("\"","\\\"") %>",
            available:<%= b.getAvailable() %> }
        <%= idx < books.size()-1 ? "," : "" %>
        <% } } %>
    ];

    const reqSearch      = document.getElementById('reqSearch');
    const reqSuggestBox  = document.getElementById('reqSuggestBox');
    const clearReqSearch = document.getElementById('clearReqSearch');
    const bookGrid       = document.getElementById('bookGrid');
    const reqCount       = document.getElementById('reqCount');
    const reqStats       = document.getElementById('reqStats');

    function filterReqBooks(q) {
        const cards = bookGrid.querySelectorAll('.req-book-card');
        let count = 0;
        cards.forEach(card => {
            const match = card.dataset.title.includes(q) ||
                card.dataset.author.includes(q) ||
                card.dataset.genre.includes(q);
            card.style.display = match ? '' : 'none';
            if (match) count++;
        });
        reqCount.textContent = count;
        reqStats.innerHTML = q
            ? `Showing <span>${count}</span> results for "<strong>${q}</strong>"`
            : `Showing <span>${count}</span> books`;
    }

    function showReqSuggestions(q) {
        if (q.length < 2) { reqSuggestBox.style.display='none'; return; }
        const matches = reqBooks.filter(b =>
            b.title.toLowerCase().includes(q) ||
            b.author.toLowerCase().includes(q) ||
            b.genre.toLowerCase().includes(q)
        ).slice(0,7);
        reqSuggestBox.innerHTML = '';
        if (matches.length === 0) {
            reqSuggestBox.innerHTML = `<div style="padding:12px 16px; color:rgba(255,255,255,0.3);
                text-align:center; font-size:0.85rem;">No books match "${q}"</div>`;
        } else {
            matches.forEach(b => {
                const div = document.createElement('div');
                div.className = 's-item';
                const idx = b.title.toLowerCase().indexOf(q.toLowerCase());
                const hl  = idx === -1 ? b.title :
                    b.title.substring(0,idx) +
                    `<span class="hl">${b.title.substring(idx,idx+q.length)}</span>` +
                    b.title.substring(idx+q.length);
                const av = b.available > 0
                    ? `<span style="color:#2ecc71;">✓ ${b.available} available</span>`
                    : `<span style="color:#e74c3c;">✗ Not available</span>`;
                div.innerHTML = `
                    <i class="fas fa-book" style="color:rgba(155,89,182,0.6); flex-shrink:0;"></i>
                    <div>
                        <div class="st">${hl}</div>
                        <div class="sm">${b.author} · <span style="color:#3498db;">${b.genre}</span> · ${av}</div>
                    </div>`;
                div.addEventListener('click', () => {
                    reqSearch.value = b.title;
                    reqSuggestBox.style.display = 'none';
                    clearReqSearch.style.display = 'block';
                    filterReqBooks(b.title.toLowerCase());
                });
                reqSuggestBox.appendChild(div);
            });
        }
        reqSuggestBox.style.display = 'block';
    }

    let reqTimer;
    reqSearch.addEventListener('input', function() {
        const q = this.value.trim().toLowerCase();
        clearReqSearch.style.display = q ? 'block' : 'none';
        clearTimeout(reqTimer);
        reqTimer = setTimeout(() => {
            if (q.length >= 2) { filterReqBooks(q); showReqSuggestions(q); }
            else if (q.length === 0) {
                bookGrid.querySelectorAll('.req-book-card').forEach(c => c.style.display = '');
                reqSuggestBox.style.display = 'none';
                const total = bookGrid.querySelectorAll('.req-book-card').length;
                reqCount.textContent = total;
                reqStats.innerHTML = `Showing <span>${total}</span> books`;
            } else { reqSuggestBox.style.display = 'none'; }
        }, 150);
    });

    clearReqSearch.addEventListener('click', () => {
        reqSearch.value = '';
        clearReqSearch.style.display = 'none';
        reqSuggestBox.style.display = 'none';
        bookGrid.querySelectorAll('.req-book-card').forEach(c => c.style.display = '');
        const total = bookGrid.querySelectorAll('.req-book-card').length;
        reqCount.textContent = total;
        reqStats.innerHTML = `Showing <span>${total}</span> books`;
        reqSearch.focus();
    });

    document.addEventListener('click', e => {
        if (!e.target.closest('.search-wrapper')) reqSuggestBox.style.display = 'none';
    });

    function showRequestConfirm(bookId, bookTitle) {
        document.getElementById('reqBookId').value = bookId;
        document.getElementById('reqPopupMsg').innerHTML =
            `You are requesting <strong>${bookTitle}</strong>.<br>
             Admin will review and respond shortly.<br>
             <span style="color:rgba(255,255,255,0.4); font-size:0.8rem; margin-top:6px; display:block;">
                 Pending requests: <%= pendingRequests %>/3
             </span>`;
        document.getElementById('requestPopup').classList.add('show');
    }

    function showReturnConfirm(borrowRecordId, bookTitle) {
        document.getElementById('retBorrowId').value = borrowRecordId;
        document.getElementById('retPopupMsg').innerHTML =
            `You are requesting to return <strong>${bookTitle}</strong>.<br>
             Admin will verify the due date and process the return.`;
        document.getElementById('returnPopup').classList.add('show');
    }

    function showBlockPopup(type, fineAmount) {
        const icon  = document.getElementById('blockIcon');
        const title = document.getElementById('blockTitle');
        const msg   = document.getElementById('blockMsg');
        if (type === 'fine') {
            icon.innerHTML  = '<i class="fas fa-coins" style="color:#f39c12;"></i>';
            title.innerHTML = '<span style="color:#f39c12;">Unpaid Fine Pending!</span>';
            msg.innerHTML   = `Pending fine: <strong style="color:#f39c12;">Rs. ${fineAmount}</strong>.<br>Clear at library counter first.`;
        } else if (type === 'requestlimit') {
            icon.innerHTML  = '<i class="fas fa-paper-plane" style="color:#9b59b6;"></i>';
            title.innerHTML = '<span style="color:#9b59b6;">3 Pending Requests!</span>';
            msg.innerHTML   = `You already have <strong style="color:#9b59b6;">3 pending requests</strong>.<br>Wait for admin to respond before sending more.`;
        } else {
            icon.innerHTML  = '<i class="fas fa-ban" style="color:#e74c3c;"></i>';
            title.innerHTML = '<span style="color:#e74c3c;">Borrow Limit Reached!</span>';
            msg.innerHTML   = `You have borrowed <strong style="color:#e74c3c;">3/3</strong> books.<br>Return a book at the library counter first.`;
        }
        document.getElementById('blockPopup').classList.add('show');
    }

    function closePopup(id) { document.getElementById(id).classList.remove('show'); }

    document.querySelectorAll('.popup-overlay').forEach(o => {
        o.addEventListener('click', e => { if (e.target === o) o.classList.remove('show'); });
    });

    <% if (isFinePending) { %>
    window.addEventListener('load', () => showBlockPopup('fine', '<%= pendingFineAmt %>'));
    <% } else if (isLimitExceeded) { %>
    window.addEventListener('load', () => showBlockPopup('limit', ''));
    <% } else if (isRequestLimitHit) { %>
    window.addEventListener('load', () => showBlockPopup('requestlimit', ''));
    <% } %>
</script>
</body>
</html>
