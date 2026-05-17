<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;600;700;800&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
    <style>
        :root {
            --teal: #0d9488; --teal-dark: #0f766e; --navy: #0f172a;
            --muted: #64748b; --border: #e2e8f0; --bg: #f8fafc; --accent: #f0fdfa;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); min-height: 100vh; display: flex; }
        h1,h2,h3 { font-family: 'Sora', sans-serif; }

        .auth-left {
            width: 45%; background: var(--navy); display: flex; flex-direction: column;
            justify-content: center; align-items: flex-start; padding: 60px;
            position: relative; overflow: hidden;
        }
        .auth-left::before {
            content: ''; position: absolute; top: -100px; right: -100px;
            width: 400px; height: 400px; border-radius: 50%;
            background: radial-gradient(circle, rgba(13,148,136,0.3), transparent 70%);
        }
        .auth-left::after {
            content: ''; position: absolute; bottom: -100px; left: -50px;
            width: 300px; height: 300px; border-radius: 50%;
            background: radial-gradient(circle, rgba(8,145,178,0.2), transparent 70%);
        }
        .auth-brand { display: flex; align-items: center; gap: 12px; margin-bottom: 60px; position: relative; z-index: 1; }
        .brand-icon { width: 44px; height: 44px; background: var(--teal); border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 1.4rem; }
        .brand-name { font-family: 'Sora', sans-serif; font-size: 1.4rem; font-weight: 700; color: white; }
        .brand-name span { color: #5eead4; }
        .auth-left h2 { font-size: 2.2rem; font-weight: 800; color: white; line-height: 1.2; margin-bottom: 16px; position: relative; z-index: 1; }
        .auth-left p { color: #94a3b8; font-size: 1rem; line-height: 1.6; max-width: 340px; position: relative; z-index: 1; }
        .features-list { margin-top: 48px; display: flex; flex-direction: column; gap: 16px; position: relative; z-index: 1; }
        .feature-item { display: flex; align-items: center; gap: 12px; }
        .feature-check { width: 28px; height: 28px; background: rgba(13,148,136,0.2); border: 1px solid rgba(94,234,212,0.3); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: #5eead4; font-size: 0.8rem; flex-shrink: 0; }
        .feature-item span { color: #cbd5e1; font-size: 0.9rem; }

        .auth-right { flex: 1; display: flex; align-items: center; justify-content: center; padding: 40px; }
        .auth-card { width: 100%; max-width: 420px; }
        .auth-card h3 { font-size: 1.6rem; font-weight: 800; color: var(--navy); margin-bottom: 6px; }
        .auth-card .subtitle { color: var(--muted); font-size: 0.9rem; margin-bottom: 32px; }
        .form-group { margin-bottom: 18px; }
        label { display: block; font-size: 0.83rem; font-weight: 600; color: #374151; margin-bottom: 6px; }
        input {
            width: 100%; padding: 12px 14px; border: 1.5px solid var(--border);
            border-radius: 9px; font-size: 0.9rem; color: var(--navy);
            font-family: 'DM Sans', sans-serif; transition: all 0.2s; outline: none;
        }
        input:focus { border-color: var(--teal); box-shadow: 0 0 0 3px rgba(13,148,136,0.1); }
        .btn-submit {
            width: 100%; padding: 13px; background: var(--teal); color: white;
            border: none; border-radius: 9px; font-size: 0.95rem; font-weight: 700;
            cursor: pointer; font-family: 'Sora', sans-serif; transition: all 0.2s;
            margin-top: 8px;
        }
        .btn-submit:hover { background: var(--teal-dark); transform: translateY(-1px); box-shadow: 0 4px 14px rgba(13,148,136,0.35); }
        .auth-footer { text-align: center; margin-top: 24px; font-size: 0.88rem; color: var(--muted); }
        .auth-footer a { color: var(--teal); font-weight: 600; text-decoration: none; }
        .auth-footer a:hover { text-decoration: underline; }
        .alert { padding: 12px 14px; border-radius: 8px; margin-bottom: 20px; font-size: 0.85rem; font-weight: 500; display: flex; align-items: center; gap: 8px; }
        .alert-error { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }
        .alert-success { background: #d1fae5; color: #065f46; border: 1px solid #a7f3d0; }
        .divider { display: flex; align-items: center; gap: 12px; margin: 24px 0; }
        .divider::before, .divider::after { content: ''; flex: 1; height: 1px; background: var(--border); }
        .divider span { font-size: 0.78rem; color: var(--muted); font-weight: 500; white-space: nowrap; }
        .demo-creds { background: var(--accent); border: 1px solid #99f6e4; border-radius: 8px; padding: 14px; margin-bottom: 20px; }
        .demo-creds h4 { font-size: 0.78rem; font-weight: 700; color: var(--teal-dark); margin-bottom: 8px; text-transform: uppercase; letter-spacing: 0.06em; }
        .cred-row { display: flex; justify-content: space-between; font-size: 0.8rem; margin-bottom: 4px; }
        .cred-row .role { color: var(--navy); font-weight: 600; }
        .cred-row .email { color: var(--muted); font-family: monospace; }
        @media (max-width: 768px) { .auth-left { display: none; } }
    </style>
</head>
<body>
<div class="auth-left">
    <div class="auth-brand">
        <div class="brand-icon">🏥</div>
        <span class="brand-name">Cure<span>Connect</span></span>
    </div>
    <h2>Your Health,<br>Our Priority</h2>
    <p>Access world-class healthcare from the comfort of your home. Book appointments, track records, and connect with top specialists.</p>
    <div class="features-list">
        <div class="feature-item"><div class="feature-check">✓</div><span>Book appointments instantly</span></div>
        <div class="feature-item"><div class="feature-check">✓</div><span>Real-time doctor availability</span></div>
        <div class="feature-item"><div class="feature-check">✓</div><span>Secure medical record storage</span></div>
        <div class="feature-item"><div class="feature-check">✓</div><span>Multi-role access control</span></div>
    </div>
</div>

<div class="auth-right">
    <div class="auth-card">
        <h3>Welcome Back</h3>
        <p class="subtitle">Sign in to your CureConnect account</p>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success">✅ <%= request.getAttribute("success") %></div>
        <% } %>
        <% if (session.getAttribute("successMessage") != null) { %>
        <div class="alert alert-success">✅ <%= session.getAttribute("successMessage") %></div>
        <% session.removeAttribute("successMessage"); %>
        <% } %>

        <div class="demo-creds">
            <h4>🔑 Demo Credentials</h4>
            <div class="cred-row"><span class="role">Admin</span><span class="email">admin@cureconnect.com / admin123</span></div>
            <div class="cred-row"><span class="role">Doctor</span><span class="email">arjun.sharma@cureconnect.com / doctor123</span></div>
            <div class="cred-row"><span class="role">Patient</span><span class="email">raj.kumar@gmail.com / patient123</span></div>
            <div class="cred-row"><span class="role">Pharmacist</span><span class="email">pharmacist@cureconnect.com / admin123</span></div>
            <div class="cred-row"><span class="role">Lab Tech</span><span class="email">lab@cureconnect.com / admin123</span></div>
        </div>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label for="email">Email Address</label>
                <input type="email" id="email" name="email" placeholder="you@example.com" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="Enter your password" required>
            </div>
            <button type="submit" class="btn-submit">Sign In →</button>
        </form>

        <div class="auth-footer">
            Don't have an account? <a href="${pageContext.request.contextPath}/register">Create one free</a>
        </div>
        <div class="auth-footer" style="margin-top:12px;">
            <a href="${pageContext.request.contextPath}/">← Back to Home</a>
        </div>
    </div>
</div>
</body>
</html>
