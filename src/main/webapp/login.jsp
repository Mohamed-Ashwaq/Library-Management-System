<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Library Management System - Login</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            min-height:100vh;
            background:linear-gradient(135deg,#1a1a2e 0%,#16213e 50%,#0f3460 100%);
            display:flex; align-items:center; justify-content:center;
            font-family:'Segoe UI',sans-serif;
        }
        .login-card {
            background:rgba(255,255,255,0.05);
            backdrop-filter:blur(10px);
            border:1px solid rgba(255,255,255,0.1);
            border-radius:20px; padding:40px;
            width:100%; max-width:420px;
            box-shadow:0 20px 60px rgba(0,0,0,0.5);
            color:white;
        }
        .icon-lib {
            font-size:3rem; display:block;
            text-align:center; margin-bottom:16px; color:#e94560;
        }
        .login-title {
            text-align:center; margin-bottom:6px;
            font-size:1.8rem; font-weight:700; letter-spacing:1px;
        }
        .login-subtitle {
            text-align:center; color:rgba(255,255,255,0.4);
            font-size:0.85rem; margin-bottom:30px;
        }
        .form-control {
            background:rgba(255,255,255,0.08);
            border:1px solid rgba(255,255,255,0.15);
            color:white; border-radius:10px; padding:12px 16px;
        }
        .form-control:focus {
            background:rgba(255,255,255,0.12);
            border-color:#e94560; color:white;
            box-shadow:0 0 0 0.2rem rgba(233,69,96,0.25);
        }
        .form-control::placeholder { color:rgba(255,255,255,0.35); }
        .form-label { color:rgba(255,255,255,0.7); font-size:0.85rem; margin-bottom:6px; }
        .btn-login {
            background:linear-gradient(135deg,#e94560,#c23152);
            border:none; border-radius:10px; padding:12px;
            font-weight:600; letter-spacing:0.5px;
            width:100%; color:white; margin-top:10px; transition:all 0.3s;
        }
        .btn-login:hover {
            transform:translateY(-2px);
            box-shadow:0 8px 20px rgba(233,69,96,0.4); color:white;
        }
        .alert-danger-custom {
            background:rgba(233,69,96,0.15);
            border:1px solid rgba(233,69,96,0.4);
            color:#ff8fa3; border-radius:10px;
            padding:10px 14px; font-size:0.85rem; margin-bottom:18px;
        }
        .password-wrapper { position:relative; }
        .toggle-password {
            position:absolute; right:14px; top:50%;
            transform:translateY(-50%);
            background:none; border:none;
            color:rgba(255,255,255,0.4); cursor:pointer;
            font-size:0.9rem; padding:0;
        }
        .toggle-password:hover { color:rgba(255,255,255,0.8); }
        .login-footer {
            text-align:center; margin-top:20px;
            color:rgba(255,255,255,0.3); font-size:0.8rem;
        }
    </style>
</head>
<body>
<div class="login-card">
    <i class="fas fa-book-open icon-lib"></i>
    <div class="login-title">LibraryMS</div>
    <div class="login-subtitle">Management System Portal</div>

    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-danger-custom">
        <i class="fas fa-exclamation-circle me-2"></i>
        <%= request.getAttribute("error") %>
    </div>
    <% } %>

    <form action="<%= request.getContextPath() %>/login" method="post">
        <div class="mb-3">
            <label class="form-label">
                <i class="fas fa-user me-1"></i> Username
            </label>
            <input type="text" name="username" class="form-control"
                   placeholder="Enter your username" required autofocus>
        </div>
        <div class="mb-3">
            <label class="form-label">
                <i class="fas fa-lock me-1"></i> Password
            </label>
            <div class="password-wrapper">
                <input type="password" name="password" id="passwordField"
                       class="form-control" placeholder="Enter your password"
                       required style="padding-right:42px;">
                <button type="button" class="toggle-password"
                        onclick="togglePassword()">
                    <i class="fas fa-eye" id="eyeIcon"></i>
                </button>
            </div>
        </div>
        <button type="submit" class="btn-login">
            <i class="fas fa-sign-in-alt me-2"></i>Sign In
        </button>
    </form>

    <div class="login-footer">
        <i class="fas fa-shield-alt me-1"></i>
        Library Management System &copy; 2026
    </div>
</div>

<script>
    function togglePassword() {
        const field   = document.getElementById('passwordField');
        const eyeIcon = document.getElementById('eyeIcon');
        if (field.type === 'password') {
            field.type = 'text';
            eyeIcon.className = 'fas fa-eye-slash';
        } else {
            field.type = 'password';
            eyeIcon.className = 'fas fa-eye';
        }
    }
</script>
</body>
</html>