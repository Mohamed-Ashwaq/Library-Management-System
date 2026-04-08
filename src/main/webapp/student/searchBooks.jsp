<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.library.model.User" %>
<%@ page import="com.library.model.Book" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"student".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String ctx = request.getContextPath();
    List<Book> books = (List<Book>) request.getAttribute("books");
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Search Books - LibraryMS</title>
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
        .btn-getback { display:block; background:linear-gradient(135deg,#e94560,#c23152); border:none; border-radius:12px; padding:14px; color:white; font-weight:700; text-align:center; text-decoration:none; margin:0 16px 20px; }
        .btn-getback:hover { color:white; }

        /* Search box */
        .search-box-wrap { background:#0d1b2a; border-radius:14px; padding:14px 20px; border:1px solid rgba(255,255,255,0.08); display:flex; gap:12px; align-items:center; margin-bottom:8px; transition:border 0.2s; }
        .search-box-wrap:focus-within { border-color:#3498db; }
        .search-box-wrap i { color:rgba(255,255,255,0.3); }
        #searchInput { flex:1; background:transparent; border:none; color:white; font-size:1rem; outline:none; }
        #searchInput::placeholder { color:rgba(255,255,255,0.3); }
        #clearBtn { background:none; border:none; color:rgba(255,255,255,0.3); cursor:pointer; display:none; font-size:0.9rem; padding:0; }
        #clearBtn:hover { color:#e74c3c; }
        .search-hint { font-size:0.78rem; color:rgba(255,255,255,0.25); margin-bottom:20px; }

        /* Stats */
        .search-stats { font-size:0.85rem; color:rgba(255,255,255,0.4); margin-bottom:12px; }
        .search-stats b { color:#3498db; }

        /* Table */
        .table-wrap { background:#0d1b2a; border-radius:14px; overflow:hidden; border:1px solid rgba(255,255,255,0.06); }
        .table-wrap table { margin:0; color:white; width:100%; border-collapse:collapse; }
        .table-wrap thead th { background:#0f3460; color:rgba(255,255,255,0.7); border:none; font-size:0.8rem; text-transform:uppercase; padding:14px 16px; }
        .table-wrap tbody tr { border-bottom:1px solid rgba(255,255,255,0.05); }
        .table-wrap tbody tr:hover { background:rgba(52,152,219,0.06); }
        .table-wrap tbody td { border:none; padding:12px 16px; font-size:0.9rem; vertical-align:middle; }
        .badge-avail   { background:rgba(46,204,113,0.15); color:#2ecc71; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(46,204,113,0.3); }
        .badge-unavail { background:rgba(231,76,60,0.15); color:#e74c3c; border-radius:20px; padding:3px 12px; font-size:0.75rem; border:1px solid rgba(231,76,60,0.3); }
        .no-results { text-align:center; padding:50px; color:rgba(255,255,255,0.3); }
        .no-results i { font-size:2rem; display:block; margin-bottom:10px; }
        .hidden { display:none !important; }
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
        <a href="<%= ctx %>/student/dashboard"   class="nav-link-custom"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
        <a href="<%= ctx %>/student/searchBooks" class="nav-link-custom active"><i class="fas fa-search"></i> Search Books</a>
        <a href="<%= ctx %>/student/requestBook" class="nav-link-custom"><i class="fas fa-paper-plane"></i> Request Book</a>
    </nav>
    <a href="<%= ctx %>/logout" class="btn-getback">
        <i class="fas fa-arrow-left me-2"></i>Get Back
    </a>
</div>

<div class="main-content">
    <h2 style="font-weight:700; margin-bottom:6px;">
        <i class="fas fa-search me-2" style="color:#3498db;"></i>Search Books
    </h2>
    <p style="color:rgba(255,255,255,0.4); margin-bottom:20px;">
        Type to instantly filter books by title, author or genre
    </p>

    <div class="search-box-wrap">
        <i class="fas fa-search"></i>
        <input type="text" id="searchInput"
               placeholder="Type to search books..."
               autocomplete="off"
               value="<%= keyword %>">
        <button id="clearBtn" onclick="clearSearch()" title="Clear">
            <i class="fas fa-times"></i>
        </button>
    </div>
    <div class="search-hint">Results filter instantly as you type — no button needed</div>

    <div class="search-stats">
        Showing <b id="countDisplay"><%= books != null ? books.size() : 0 %></b> book(s)
    </div>

    <div class="table-wrap">
        <table>
            <thead>
            <tr><th>#</th><th>Title</th><th>Author</th><th>Genre</th><th>Available</th></tr>
            </thead>
            <tbody id="bookBody">
            <% if (books != null && !books.isEmpty()) {
                int i = 1;
                for (Book b : books) {
                    String safeTitle  = b.getTitle() != null  ? b.getTitle().toLowerCase()  : "";
                    String safeAuthor = b.getAuthor() != null ? b.getAuthor().toLowerCase() : "";
                    String safeGenre  = b.getGenre() != null  ? b.getGenre().toLowerCase()  : "";
            %>
            <tr class="brow"
                data-search="<%= (safeTitle + " " + safeAuthor + " " + safeGenre).replace("\"","") %>">
                <td class="rnum" style="color:rgba(255,255,255,0.3);"><%= i++ %></td>
                <td style="font-weight:600;">
                    <i class="fas fa-book me-2" style="color:rgba(52,152,219,0.5);"></i><%= b.getTitle() %>
                </td>
                <td style="color:rgba(255,255,255,0.6);"><%= b.getAuthor() %></td>
                <td>
                    <span style="background:rgba(52,152,219,0.1); border:1px solid rgba(52,152,219,0.3); border-radius:20px; padding:3px 10px; font-size:0.75rem; color:#3498db;">
                        <%= b.getGenre() %>
                    </span>
                </td>
                <td>
                    <% if (b.getAvailable() > 0) { %>
                    <span class="badge-avail"><i class="fas fa-check me-1"></i><%= b.getAvailable() %> Available</span>
                    <% } else { %>
                    <span class="badge-unavail"><i class="fas fa-times me-1"></i>Not Available</span>
                    <% } %>
                </td>
            </tr>
            <% } } else { %>
            <tr id="emptyRow">
                <td colspan="5"><div class="no-results"><i class="fas fa-book-open"></i>No books in library.</div></td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<script>
    var searchInput  = document.getElementById('searchInput');
    var clearBtn     = document.getElementById('clearBtn');
    var countDisplay = document.getElementById('countDisplay');
    var bookBody     = document.getElementById('bookBody');
    var noResultRow  = null;

    // Show clear button if input has value on load
    if (searchInput.value.length > 0) {
        clearBtn.style.display = 'block';
        doFilter(searchInput.value);
    }

    searchInput.addEventListener('keyup', function () {
        doFilter(this.value);
    });

    searchInput.addEventListener('input', function () {
        doFilter(this.value);
    });

    function doFilter(val) {
        var q = val.trim().toLowerCase();

        clearBtn.style.display = val.length > 0 ? 'block' : 'none';

        var rows = bookBody.querySelectorAll('tr.brow');
        var count = 0;
        var num = 1;

        rows.forEach(function(row) {
            var data = row.getAttribute('data-search') || '';
            if (q === '' || data.indexOf(q) !== -1) {
                row.style.display = '';
                row.querySelector('.rnum').textContent = num++;
                count++;
            } else {
                row.style.display = 'none';
            }
        });

        // Show/hide no result row
        if (noResultRow) {
            noResultRow.parentNode.removeChild(noResultRow);
            noResultRow = null;
        }
        if (count === 0 && q !== '') {
            noResultRow = document.createElement('tr');
            noResultRow.innerHTML = '<td colspan="5"><div class="no-results"><i class="fas fa-search"></i>No books found for "<strong>' + val + '</strong>"</div></td>';
            bookBody.appendChild(noResultRow);
        }

        countDisplay.textContent = count;
    }

    function clearSearch() {
        searchInput.value = '';
        clearBtn.style.display = 'none';
        doFilter('');
        searchInput.focus();
    }
</script>
</body>
</html>
