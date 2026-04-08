<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.BorrowRecord" %>
<%@ page import="com.library.dao.BookRequestDAO" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<BorrowRecord> activeBorrows =
            (List<BorrowRecord>) request.getAttribute("activeBorrows");
    List<BorrowRecord> borrowHistory =
            (List<BorrowRecord>) request.getAttribute("borrowHistory");
    int pendingCount = new BookRequestDAO().getPendingCount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Return Book - Admin</title>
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
        .section-title { font-weight:700; font-size:1.1rem; margin-bottom:16px; margin-top:30px; color:white; }
        .table-custom { background:#16213e; border-radius:14px; overflow:hidden; border:1px solid rgba(255,255,255,0.06); margin-bottom:30px; }
        .table-custom table { margin:0; color:white; width:100%; }
        .table-custom thead th { background:#0f3460; color:rgba(255,255,255,0.7); border:none; font-size:0.8rem; text-transform:uppercase; padding:14px 16px; }
        .table-custom tbody tr { border-bottom:1px solid rgba(255,255,255,0.05); }
        .table-custom tbody tr:hover { background:rgba(255,255,255,0.03); }
        .table-custom tbody td { border:none; padding:12px 16px; font-size:0.88rem; vertical-align:middle; }
        .badge-overdue { background:rgba(231,76,60,0.2); color:#e74c3c; border-radius:20px; padding:4px 12px; font-size:0.75rem; border:1px solid rgba(231,76,60,0.4); display:inline-block; }
        .badge-fine { background:rgba(243,156,18,0.2); color:#f39c18; border-radius:20px; padding:4px 12px; font-size:0.75rem; border:1px solid rgba(243,156,18,0.4); display:inline-block; }
        .badge-ok { background:rgba(46,204,113,0.2); color:#2ecc71; border-radius:20px; padding:4px 12px; font-size:0.75rem; border:1px solid rgba(46,204,113,0.4); display:inline-block; }
        .badge-paid { background:rgba(52,73,94,0.5); color:rgba(255,255,255,0.4); border-radius:20px; padding:4px 12px; font-size:0.75rem; display:inline-block; }
        .badge-returned { background:rgba(52,73,94,0.4); color:rgba(255,255,255,0.4); border-radius:20px; padding:4px 12px; font-size:0.75rem; display:inline-block; }
        .btn-return { background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:8px; padding:7px 16px; color:white; font-size:0.82rem; font-weight:600; cursor:pointer; transition:all 0.2s; white-space:nowrap; }
        .btn-return:hover { transform:translateY(-1px); box-shadow:0 4px 10px rgba(233,69,96,0.5); }
        .btn-pay { background:linear-gradient(135deg,#f39c12,#e67e22); border:none; border-radius:8px; padding:7px 16px; color:white; font-size:0.82rem; font-weight:600; cursor:pointer; transition:all 0.2s; white-space:nowrap; }
        .btn-pay:hover { transform:translateY(-1px); box-shadow:0 4px 10px rgba(243,156,18,0.4); }
        .alert-success-custom { background:rgba(46,204,113,0.15); border:1px solid rgba(46,204,113,0.4); color:#2ecc71; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .alert-error-custom { background:rgba(231,76,60,0.15); border:1px solid rgba(231,76,60,0.4); color:#e74c3c; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .fine-rules { background:#16213e; border-radius:14px; padding:20px; border:1px solid rgba(255,255,255,0.06); margin-bottom:24px; }
        .fine-rules h6 { color:#f39c12; font-weight:700; margin-bottom:12px; }
        .fine-rules p { color:rgba(255,255,255,0.5); font-size:0.85rem; margin:6px 0; }
        .count-badge { background:rgba(243,156,18,0.2); border-radius:20px; padding:2px 10px; font-size:0.8rem; margin-left:8px; color:#f39c12; }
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
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-undo me-2" style="color:#e94560;"></i>Return Book & Fines
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:24px;">
        Manage book returns and overdue fines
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

    <div class="fine-rules">
        <h6><i class="fas fa-info-circle me-2"></i>Fine Rules</h6>
        <p><i class="fas fa-check me-2" style="color:#2ecc71;"></i>First 14 days — No fine</p>
        <p><i class="fas fa-exclamation me-2" style="color:#e74c3c;"></i>After 14 days — Rs. 5 per extra day</p>
        <p><i class="fas fa-calculator me-2" style="color:#f39c12;"></i>Example: kept 20 days = 6 extra × Rs.5 = Rs.30 fine</p>
    </div>

    <div class="section-title">
        <i class="fas fa-clock me-2" style="color:#f39c12;"></i>
        Currently Borrowed Books
        <span class="count-badge">
            <%= activeBorrows != null ? activeBorrows.size() : 0 %> active
        </span>
    </div>

    <div class="table-custom">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Student</th>
                <th>Book Title</th>
                <th>Borrowed On</th>
                <th>Days Kept</th>
                <th>Fine</th>
                <th>Status</th>
                <th>Action</th>
            </tr>
            </thead>
            <tbody>
            <% if (activeBorrows != null && !activeBorrows.isEmpty()) {
                int i = 1;
                for (BorrowRecord rec : activeBorrows) {
                    long days = rec.getDaysBorrowed();
                    double fine = days > 14 ? (days - 14) * 5.0 : 0.0;
                    boolean overdue = days > 14;
            %>
            <tr>
                <td style="color:rgba(255,255,255,0.3);"><%= i++ %></td>
                <td>
                    <div style="font-weight:600;"><%= rec.getFullName() %></div>
                    <div style="font-size:0.78rem; color:rgba(255,255,255,0.4);">
                        @<%= rec.getUsername() %>
                    </div>
                </td>
                <td style="font-weight:600;"><%= rec.getBookTitle() %></td>
                <td style="color:rgba(255,255,255,0.5); font-size:0.83rem;">
                    <%= rec.getBorrowDate() != null
                            ? rec.getBorrowDate().toString().substring(0,16) : "-" %>
                </td>
                <td style="text-align:center;">
                        <span class="<%= overdue ? "badge-overdue" : "badge-ok" %>">
                            <%= days %> days
                        </span>
                </td>
                <td style="text-align:center;">
                    <% if (fine > 0) { %>
                    <span class="badge-fine">
                                Rs. <%= String.format("%.0f", fine) %>
                            </span>
                    <% } else { %>
                    <span class="badge-ok">No Fine</span>
                    <% } %>
                </td>
                <td>
                    <% if (overdue) { %>
                    <span class="badge-overdue">Overdue</span>
                    <% } else { %>
                    <span class="badge-ok">On Time</span>
                    <% } %>
                </td>
                <td>
                    <form action="<%= ctx %>/admin/returnBook" method="post"
                          onsubmit="return confirm('Confirm return of this book?');">
                        <input type="hidden" name="action"   value="return">
                        <input type="hidden" name="borrowId" value="<%= rec.getId() %>">
                        <button type="submit" class="btn-return">
                            <i class="fas fa-undo me-1"></i>Return
                        </button>
                    </form>
                </td>
            </tr>
            <% } } else { %>
            <tr>
                <td colspan="8" style="text-align:center; padding:30px;
                        color:rgba(255,255,255,0.3);">No books currently borrowed.</td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

    <div class="section-title">
        <i class="fas fa-history me-2" style="color:#3498db;"></i>
        Returned Books & Fine Records
    </div>

    <div class="table-custom">
        <table class="table">
            <thead>
            <tr>
                <th>#</th>
                <th>Student</th>
                <th>Book Title</th>
                <th>Borrowed</th>
                <th>Returned</th>
                <th>Days</th>
                <th>Fine</th>
                <th>Fine Status</th>
                <th>Action</th>
            </tr>
            </thead>
            <tbody>
            <% if (borrowHistory != null && !borrowHistory.isEmpty()) {
                int i = 1;
                boolean anyReturned = false;
                for (BorrowRecord rec : borrowHistory) {
                    if (rec.getReturnDate() == null) continue;
                    anyReturned = true;
            %>
            <tr>
                <td style="color:rgba(255,255,255,0.3);"><%= i++ %></td>
                <td>
                    <div style="font-weight:600;"><%= rec.getFullName() %></div>
                    <div style="font-size:0.78rem; color:rgba(255,255,255,0.4);">
                        @<%= rec.getUsername() %>
                    </div>
                </td>
                <td style="font-weight:600;"><%= rec.getBookTitle() %></td>
                <td style="color:rgba(255,255,255,0.5); font-size:0.82rem;">
                    <%= rec.getBorrowDate() != null
                            ? rec.getBorrowDate().toString().substring(0,16) : "-" %>
                </td>
                <td style="color:rgba(255,255,255,0.5); font-size:0.82rem;">
                    <%= rec.getReturnDate() != null
                            ? rec.getReturnDate().toString().substring(0,16) : "-" %>
                </td>
                <td style="text-align:center;">
                        <span class="badge-returned">
                            <%= rec.getDaysBorrowed() %> days
                        </span>
                </td>
                <td style="text-align:center;">
                    <% if (rec.getFineAmount() > 0) { %>
                    <span class="badge-fine">
                                Rs. <%= String.format("%.0f", rec.getFineAmount()) %>
                            </span>
                    <% } else { %>
                    <span style="color:rgba(255,255,255,0.3);
                                         font-size:0.82rem;">None</span>
                    <% } %>
                </td>
                <td style="text-align:center;">
                    <% if (rec.getFineAmount() <= 0) { %>
                    <span class="badge-ok">No Fine</span>
                    <% } else if (rec.isFinePaid()) { %>
                    <span class="badge-paid">
                                <i class="fas fa-check me-1"></i>Paid
                            </span>
                    <% } else { %>
                    <span class="badge-fine">Unpaid</span>
                    <% } %>
                </td>
                <td>
                    <% if (rec.getFineAmount() > 0 && !rec.isFinePaid()) { %>
                    <form action="<%= ctx %>/admin/returnBook" method="post">
                        <input type="hidden" name="action"   value="payFine">
                        <input type="hidden" name="borrowId" value="<%= rec.getId() %>">
                        <button type="submit" class="btn-pay">
                            <i class="fas fa-check me-1"></i>Mark Paid
                        </button>
                    </form>
                    <% } else { %>
                    <span style="color:rgba(255,255,255,0.2);
                                         font-size:0.82rem;">—</span>
                    <% } %>
                </td>
            </tr>
            <%  }
                if (!anyReturned) { %>
            <tr>
                <td colspan="9" style="text-align:center; padding:30px;
                        color:rgba(255,255,255,0.3);">No returned books yet.</td>
            </tr>
            <% } } else { %>
            <tr>
                <td colspan="9" style="text-align:center; padding:30px;
                        color:rgba(255,255,255,0.3);">No borrow history found.</td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>