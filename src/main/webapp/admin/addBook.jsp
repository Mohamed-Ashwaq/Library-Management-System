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
    <title>Add/Delete Book - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        * { box-sizing: border-box; }
        body { background:#0f0f1a; color:white; font-family:'Segoe UI',sans-serif; min-height:100vh; margin:0; }

        /* ── Sidebar ── */
        .sidebar { width:240px; background:#16213e; min-height:100vh; position:fixed; top:0; left:0; display:flex; flex-direction:column; border-right:1px solid rgba(255,255,255,0.08); z-index:100; }
        .sidebar-logo { padding:24px 20px 16px; font-size:1.3rem; font-weight:700; color:#e94560; border-bottom:1px solid rgba(255,255,255,0.08); }
        .sidebar-logo span { color:white; font-weight:300; }
        .sidebar-user { padding:16px 20px; border-bottom:1px solid rgba(255,255,255,0.08); }
        .badge-admin { background:#e94560; border-radius:6px; padding:2px 8px; font-size:0.7rem; font-weight:600; }
        .nav-link-custom { display:flex; align-items:center; gap:12px; padding:12px 20px; color:rgba(255,255,255,0.6); text-decoration:none; transition:all 0.2s; border-left:3px solid transparent; }
        .nav-link-custom:hover, .nav-link-custom.active { color:white; background:rgba(233,69,96,0.1); border-left-color:#e94560; }
        .nav-link-custom i { width:18px; }
        .notif-badge { background:#e94560; color:white; border-radius:50%; width:18px; height:18px; font-size:0.65rem; display:inline-flex; align-items:center; justify-content:center; font-weight:700; margin-left:auto; }
        .logout-btn { margin:auto 20px 20px; background:rgba(233,69,96,0.1); border:1px solid rgba(233,69,96,0.3); color:#e94560; border-radius:10px; padding:10px; text-align:center; text-decoration:none; display:block; font-size:0.9rem; }
        .logout-btn:hover { background:rgba(233,69,96,0.2); color:#e94560; }

        /* ── Main ── */
        .main-content { margin-left:240px; padding:30px; }

        /* ── Form Card ── */
        .add-form-card { background:#16213e; border-radius:16px; border:1px solid rgba(255,255,255,0.06); padding:28px; margin-bottom:24px; }
        .add-form-card h5 { font-weight:700; margin-bottom:20px; color:white; }
        .form-control, .form-select { background:rgba(255,255,255,0.07) !important; border:1px solid rgba(255,255,255,0.12) !important; color:white !important; border-radius:10px; padding:10px 14px; }
        .form-control:focus, .form-select:focus { background:rgba(255,255,255,0.1) !important; border-color:#2ecc71 !important; color:white !important; box-shadow:0 0 0 0.2rem rgba(46,204,113,0.2) !important; }
        .form-control::placeholder { color:rgba(255,255,255,0.3); }
        .form-select option { background:#16213e; color:white; }
        .form-label { color:rgba(255,255,255,0.7); font-size:0.85rem; margin-bottom:6px; }
        .btn-add { background:linear-gradient(135deg,#2ecc71,#27ae60); border:none; border-radius:10px; padding:11px 28px; color:white; font-weight:700; cursor:pointer; transition:all 0.3s; }
        .btn-add:hover { transform:translateY(-2px); box-shadow:0 6px 16px rgba(46,204,113,0.4); }

        /* ── Search ── */
        .search-wrapper { position:relative; margin-bottom:16px; }
        .search-input-box { background:#16213e; border-radius:12px; padding:14px 18px; border:1px solid rgba(255,255,255,0.08); display:flex; gap:12px; align-items:center; }
        .search-input-box input { flex:1; background:transparent; border:none; color:white; font-size:0.9rem; outline:none; }
        .search-input-box input::placeholder { color:rgba(255,255,255,0.3); }
        .search-input-box i { color:rgba(255,255,255,0.3); }
        .clear-search { background:none; border:none; color:rgba(255,255,255,0.3); cursor:pointer; padding:0; display:none; }
        .clear-search:hover { color:#e74c3c; }
        .suggest-dropdown { position:absolute; top:100%; left:0; right:0; background:#16213e; border:1px solid rgba(46,204,113,0.3); border-radius:12px; margin-top:4px; max-height:240px; overflow-y:auto; z-index:999; display:none; box-shadow:0 10px 30px rgba(0,0,0,0.5); }
        .suggest-item { padding:10px 16px; cursor:pointer; border-bottom:1px solid rgba(255,255,255,0.05); font-size:0.86rem; color:white; transition:background 0.15s; }
        .suggest-item:hover { background:rgba(46,204,113,0.1); }
        .suggest-item .s-title { font-weight:600; }
        .suggest-item .s-meta  { font-size:0.75rem; color:rgba(255,255,255,0.4); margin-top:2px; }
        .highlight { color:#2ecc71; }

        /* ── Alerts ── */
        .alert-success-custom { background:rgba(46,204,113,0.15); border:1px solid rgba(46,204,113,0.4); color:#2ecc71; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .alert-error-custom   { background:rgba(231,76,60,0.15);  border:1px solid rgba(231,76,60,0.4);  color:#e74c3c; border-radius:10px; padding:14px 18px; margin-bottom:20px; }
        .section-title { font-weight:700; font-size:1.1rem; margin-bottom:12px; color:white; }
        .search-stats { font-size:0.85rem; color:rgba(255,255,255,0.4); margin-bottom:12px; }
        .search-stats span { color:#2ecc71; font-weight:600; }

        /* ── DELETE BOOTSTRAP TABLE — use pure div grid instead ── */
        .books-list { background:#16213e; border-radius:14px; border:1px solid rgba(255,255,255,0.06); overflow:hidden; }

        .books-header {
            display: grid;
            grid-template-columns: 44px 1fr 170px 130px 70px 130px 100px;
            background: #0f3460;
            padding: 12px 16px;
            gap: 8px;
        }
        .books-header span {
            font-size: 0.73rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            color: rgba(255,255,255,0.6);
        }

        .book-row {
            display: grid;
            grid-template-columns: 44px 1fr 170px 130px 70px 130px 100px;
            padding: 11px 16px;
            gap: 8px;
            border-bottom: 1px solid rgba(255,255,255,0.05);
            align-items: center;
            background: #16213e;
            transition: background 0.15s;
        }
        .book-row:last-child { border-bottom: none; }
        .book-row:hover { background: rgba(255,255,255,0.04); }
        .book-row.hidden { display: none; }

        /* Cell colours — all explicit, Bootstrap cannot touch divs */
        .cell-num    { color: rgba(255,255,255,0.35); font-size:0.82rem; }
        .cell-title  { font-weight:600; color:#ffffff; font-size:0.88rem; display:flex; align-items:center; gap:8px; }
        .cell-title i { color:rgba(52,152,219,0.55); flex-shrink:0; }
        .cell-author { color: rgba(255,255,255,0.6); font-size:0.87rem; }
        .cell-genre  { font-size:0.87rem; }
        .cell-total  { color:#ffffff; font-size:0.87rem; text-align:center; }
        .cell-avail  { font-size:0.82rem; }
        .cell-action { font-size:0.82rem; }

        .genre-badge  { background:rgba(52,152,219,0.1); border:1px solid rgba(52,152,219,0.3); border-radius:20px; padding:3px 10px; font-size:0.75rem; color:#3498db; display:inline-block; }
        .badge-avail  { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(46,204,113,0.3); display:inline-block; }
        .badge-unavail{ background:rgba(231,76,60,0.15);  color:#e74c3c; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(231,76,60,0.3); display:inline-block; }
        .btn-delete   { background:rgba(231,76,60,0.15); border:1px solid rgba(231,76,60,0.3); color:#e74c3c; border-radius:8px; padding:5px 14px; font-size:0.8rem; font-weight:600; cursor:pointer; transition:all 0.2s; }
        .btn-delete:hover { background:rgba(231,76,60,0.3); }

        .empty-state { padding:40px; text-align:center; color:rgba(255,255,255,0.3); }
        .empty-state i { font-size:2.5rem; display:block; margin-bottom:10px; opacity:0.3; }
    </style>
</head>
<body>

<!-- ══════════════ SIDEBAR ══════════════ -->
<div class="sidebar">
    <div class="sidebar-logo"><i class="fas fa-book-open me-2"></i>Library<span>MS</span></div>
    <div class="sidebar-user">
        <div style="font-size:0.85rem; color:rgba(255,255,255,0.5);">Logged in as</div>
        <div style="font-weight:600; margin:2px 0;"><%= user.getFullName() %></div>
        <span class="badge-admin">ADMIN</span>
    </div>
    <nav style="flex:1; padding-top:12px;">
        <a href="<%= ctx %>/admin/dashboard"       class="nav-link-custom"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
        <a href="<%= ctx %>/admin/logs"            class="nav-link-custom"><i class="fas fa-clipboard-list"></i> Entry/Exit Logs</a>
        <a href="<%= ctx %>/admin/registerMember"  class="nav-link-custom"><i class="fas fa-user-plus"></i> Register Member</a>
        <a href="<%= ctx %>/admin/addBook"         class="nav-link-custom active"><i class="fas fa-plus-circle"></i> Add / Delete Book</a>
        <a href="<%= ctx %>/admin/bookRequests"    class="nav-link-custom">
            <i class="fas fa-bell"></i> Book Requests
            <% if (pendingCount > 0) { %><span class="notif-badge"><%= pendingCount %></span><% } %>
        </a>
    </nav>
    <a href="<%= ctx %>/logout" class="logout-btn"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<!-- ══════════════ MAIN CONTENT ══════════════ -->
<div class="main-content">
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-plus-circle me-2" style="color:#2ecc71;"></i>Add / Delete Book
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:24px;">Add new books or remove existing ones</p>

    <% if (request.getAttribute("message") != null) { %>
    <div class="alert-success-custom"><i class="fas fa-check-circle me-2"></i><%= request.getAttribute("message") %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error-custom"><i class="fas fa-exclamation-circle me-2"></i><%= request.getAttribute("error") %></div>
    <% } %>

    <!-- Add Book Form -->
    <div class="add-form-card">
        <h5><i class="fas fa-plus me-2" style="color:#2ecc71;"></i>Add New Book</h5>
        <form action="<%= ctx %>/admin/addBook" method="post">
            <input type="hidden" name="action" value="add">
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-book me-1"></i> Title *</label>
                    <input type="text" name="title" class="form-control" placeholder="Enter book title" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-user-pen me-1"></i> Author *</label>
                    <input type="text" name="author" class="form-control" placeholder="Enter author name" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-tag me-1"></i> Genre *</label>
                    <select name="genre" class="form-select" required>
                        <option value="" disabled selected>Select genre</option>
                        <option>Fiction</option><option>Science Fiction</option>
                        <option>Mystery</option><option>Computer Science</option>
                        <option>Self Help</option><option>History</option>
                        <option>Biography</option><option>Science</option>
                        <option>Romance</option><option>Fantasy</option>
                        <option>Horror</option><option>Philosophy</option>
                        <option>Education</option><option>Other</option>
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label"><i class="fas fa-hashtag me-1"></i> Quantity *</label>
                    <input type="number" name="quantity" class="form-control" placeholder="Number of copies" min="1" max="100" required>
                </div>
                <div class="col-12">
                    <button type="submit" class="btn-add"><i class="fas fa-plus me-2"></i>Add Book</button>
                </div>
            </div>
        </form>
    </div>

    <!-- Section Title -->
    <div class="section-title">
        <i class="fas fa-list me-2" style="color:#3498db;"></i>
        All Books
        <span style="background:rgba(52,152,219,0.2); border-radius:20px; padding:2px 10px; font-size:0.8rem; margin-left:8px; color:#3498db;">
            <span id="bookCount"><%= books != null ? books.size() : 0 %></span> books
        </span>
    </div>

    <!-- Live Search -->
    <div class="search-wrapper">
        <div class="search-input-box">
            <i class="fas fa-search"></i>
            <input type="text" id="bookSearch"
                   placeholder="Search books by title, author or genre (type 2 letters)..."
                   autocomplete="off">
            <button class="clear-search" id="clearBookSearch" type="button">
                <i class="fas fa-times"></i>
            </button>
        </div>
        <div class="suggest-dropdown" id="bookSuggestBox"></div>
    </div>

    <div class="search-stats" id="bookSearchStats">
        Showing <span id="bookResultCount"><%= books != null ? books.size() : 0 %></span> books
    </div>

    <!-- ── BOOTSTRAP-PROOF DIV TABLE ── -->
    <div class="books-list">

        <!-- Header -->
        <div class="books-header">
            <span>#</span>
            <span>Title</span>
            <span>Author</span>
            <span>Genre</span>
            <span>Total</span>
            <span>Available</span>
            <span>Action</span>
        </div>

        <!-- Rows -->
        <div id="bookTableBody">
            <% if (books != null && !books.isEmpty()) {
                int i = 1;
                for (Book b : books) { %>
            <div class="book-row"
                 data-title="<%= b.getTitle().toLowerCase() %>"
                 data-author="<%= b.getAuthor().toLowerCase() %>"
                 data-genre="<%= b.getGenre().toLowerCase() %>">

                <div class="cell-num rn"><%= i++ %></div>

                <div class="cell-title">
                    <i class="fas fa-book"></i>
                    <%= b.getTitle() %>
                </div>

                <div class="cell-author"><%= b.getAuthor() %></div>

                <div class="cell-genre">
                    <span class="genre-badge"><%= b.getGenre() %></span>
                </div>

                <div class="cell-total" style="text-align:center;"><%= b.getQuantity() %></div>

                <div class="cell-avail">
                    <% if (b.getAvailable() > 0) { %>
                    <span class="badge-avail"><%= b.getAvailable() %> Available</span>
                    <% } else { %>
                    <span class="badge-unavail">Not Available</span>
                    <% } %>
                </div>

                <div class="cell-action">
                    <form action="<%= ctx %>/admin/addBook" method="post"
                          onsubmit="return confirm('Delete this book permanently?');" style="margin:0;">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="bookId" value="<%= b.getId() %>">
                        <button type="submit" class="btn-delete">
                            <i class="fas fa-trash me-1"></i>Delete
                        </button>
                    </form>
                </div>
            </div>
            <% } } else { %>
            <div class="empty-state">
                <i class="fas fa-book-open"></i>
                No books found.
            </div>
            <% } %>
        </div><%-- end #bookTableBody --%>
    </div><%-- end .books-list --%>
</div><%-- end .main-content --%>

<script>
    const allBookData = [
        <% if (books != null) {
            for (int idx = 0; idx < books.size(); idx++) {
                Book b = books.get(idx); %>
        { title:"<%= b.getTitle().replace("\"","\\\"") %>",
            author:"<%= b.getAuthor().replace("\"","\\\"") %>",
            genre:"<%= b.getGenre().replace("\"","\\\"") %>" }
        <%= idx < books.size()-1 ? "," : "" %>
        <% } } %>
    ];

    const bookSearch      = document.getElementById('bookSearch');
    const bookSuggestBox  = document.getElementById('bookSuggestBox');
    const clearBookSearch = document.getElementById('clearBookSearch');
    const bookTableBody   = document.getElementById('bookTableBody');
    const bookResultCount = document.getElementById('bookResultCount');
    const bookSearchStats = document.getElementById('bookSearchStats');

    function getRows() { return bookTableBody.querySelectorAll('.book-row'); }

    function filterBooks(q) {
        const rows = getRows();
        let count = 0, rn = 1;
        rows.forEach(row => {
            const match = row.dataset.title.includes(q)  ||
                row.dataset.author.includes(q) ||
                row.dataset.genre.includes(q);
            row.style.display = match ? '' : 'none';
            if (match) { row.querySelector('.rn').textContent = rn++; count++; }
        });
        let nr = document.getElementById('noResRow');
        if (count === 0 && rows.length > 0) {
            if (!nr) {
                nr = document.createElement('div'); nr.id = 'noResRow';
                nr.style.cssText = 'padding:30px; text-align:center; color:rgba(255,255,255,0.3);';
                nr.innerHTML = `No books match "<strong>${q}</strong>"`;
                bookTableBody.appendChild(nr);
            }
        } else { if (nr) nr.remove(); }
        bookResultCount.textContent = count;
        bookSearchStats.innerHTML = q
            ? `Showing <span style="color:#2ecc71;font-weight:600;">${count}</span> results for "<strong>${q}</strong>"`
            : `Showing <span style="color:#2ecc71;font-weight:600;">${count}</span> books`;
    }

    function showBookSuggestions(q) {
        if (q.length < 2) { bookSuggestBox.style.display='none'; return; }
        const matches = allBookData.filter(b =>
            b.title.toLowerCase().includes(q)  ||
            b.author.toLowerCase().includes(q) ||
            b.genre.toLowerCase().includes(q)
        ).slice(0,7);
        bookSuggestBox.innerHTML = '';
        if (matches.length === 0) {
            bookSuggestBox.innerHTML =
                `<div style="padding:12px 16px;color:rgba(255,255,255,0.3);font-size:0.85rem;text-align:center;">No books match "${q}"</div>`;
        } else {
            matches.forEach(b => {
                const div = document.createElement('div');
                div.className = 'suggest-item';
                const idx2 = b.title.toLowerCase().indexOf(q.toLowerCase());
                const hl   = idx2 === -1 ? b.title
                    : b.title.substring(0,idx2) +
                    `<span class="highlight">${b.title.substring(idx2,idx2+q.length)}</span>` +
                    b.title.substring(idx2+q.length);
                div.innerHTML = `
                    <div class="s-title"><i class="fas fa-book me-2" style="color:rgba(52,152,219,0.5);"></i>${hl}</div>
                    <div class="s-meta">${b.author} &nbsp;·&nbsp; <span style="color:#3498db;">${b.genre}</span></div>`;
                div.addEventListener('click', () => {
                    bookSearch.value = b.title;
                    bookSuggestBox.style.display = 'none';
                    clearBookSearch.style.display = 'block';
                    filterBooks(b.title.toLowerCase());
                });
                bookSuggestBox.appendChild(div);
            });
        }
        bookSuggestBox.style.display = 'block';
    }

    let timer;
    bookSearch.addEventListener('input', function() {
        const q = this.value.trim().toLowerCase();
        clearBookSearch.style.display = q ? 'block' : 'none';
        clearTimeout(timer);
        timer = setTimeout(() => {
            if (q.length >= 2) { filterBooks(q); showBookSuggestions(q); }
            else if (q.length === 0) {
                getRows().forEach((r,i) => { r.style.display=''; r.querySelector('.rn').textContent=i+1; });
                const nr = document.getElementById('noResRow'); if (nr) nr.remove();
                const total = getRows().length;
                bookResultCount.textContent = total;
                bookSuggestBox.style.display = 'none';
                bookSearchStats.innerHTML = `Showing <span style="color:#2ecc71;font-weight:600;">${total}</span> books`;
            } else { bookSuggestBox.style.display='none'; }
        }, 150);
    });

    clearBookSearch.addEventListener('click', () => {
        bookSearch.value = '';
        clearBookSearch.style.display = 'none';
        bookSuggestBox.style.display = 'none';
        getRows().forEach((r,i) => { r.style.display=''; r.querySelector('.rn').textContent=i+1; });
        const nr = document.getElementById('noResRow'); if (nr) nr.remove();
        const total = getRows().length;
        bookResultCount.textContent = total;
        bookSearchStats.innerHTML = `Showing <span style="color:#2ecc71;font-weight:600;">${total}</span> books`;
        bookSearch.focus();
    });

    document.addEventListener('click', e => {
        if (!e.target.closest('.search-wrapper')) bookSuggestBox.style.display='none';
    });
</script>
</body>
</html>
