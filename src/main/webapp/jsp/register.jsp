<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        :root { --teal:#0d9488; --teal-dark:#0f766e; --navy:#0f172a; --muted:#64748b; --border:#e2e8f0; --bg:#f8fafc; --accent:#f0fdfa; }
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); min-height:100vh; display:flex; align-items:center; justify-content:center; padding:40px 20px; }
        h1,h2,h3 { font-family:'Sora',sans-serif; }
        .auth-wrapper { width:100%; max-width:500px; }
        .back-link { display:inline-flex; align-items:center; gap:6px; color:var(--muted); text-decoration:none; font-size:0.88rem; margin-bottom:24px; }
        .back-link:hover { color:var(--teal); }
        .auth-card { background:white; border-radius:20px; border:1px solid var(--border); padding:40px; box-shadow:0 8px 32px rgba(0,0,0,0.07); }
        .brand { display:flex; align-items:center; gap:10px; margin-bottom:28px; }
        .brand-icon { width:38px; height:38px; background:var(--teal); border-radius:9px; display:flex; align-items:center; justify-content:center; font-size:1.2rem; }
        .brand-name { font-family:'Sora',sans-serif; font-weight:700; font-size:1.1rem; color:var(--navy); }
        .brand-name span { color:var(--teal); }
        .auth-card h3 { font-size:1.5rem; font-weight:800; color:var(--navy); margin-bottom:6px; }
        .subtitle { color:var(--muted); font-size:0.88rem; margin-bottom:28px; }
        .form-row { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
        .form-group { margin-bottom:16px; }
        label { display:block; font-size:0.82rem; font-weight:600; color:#374151; margin-bottom:5px; }
        input, select { width:100%; padding:11px 14px; border:1.5px solid var(--border); border-radius:8px; font-size:0.9rem; color:var(--navy); font-family:'DM Sans',sans-serif; outline:none; transition:all 0.2s; }
        input:focus, select:focus { border-color:var(--teal); box-shadow:0 0 0 3px rgba(13,148,136,0.1); }
        .btn-submit { width:100%; padding:13px; background:var(--teal); color:white; border:none; border-radius:9px; font-size:0.95rem; font-weight:700; cursor:pointer; font-family:'Sora',sans-serif; transition:all 0.2s; margin-top:8px; }
        .btn-submit:hover { background:var(--teal-dark); transform:translateY(-1px); box-shadow:0 4px 14px rgba(13,148,136,0.35); }
        .auth-footer { text-align:center; margin-top:20px; font-size:0.88rem; color:var(--muted); }
        .auth-footer a { color:var(--teal); font-weight:600; text-decoration:none; }
        .alert { padding:12px 14px; border-radius:8px; margin-bottom:18px; font-size:0.85rem; font-weight:500; }
        .alert-error { background:#fee2e2; color:#991b1b; border:1px solid #fecaca; }
        .terms { font-size:0.78rem; color:var(--muted); text-align:center; margin-top:14px; line-height:1.5; }
        @media(max-width:480px) { .form-row { grid-template-columns:1fr; } .auth-card { padding:28px 20px; } }
    </style>
</head>
<body>
<div class="auth-wrapper">
    <a href="${pageContext.request.contextPath}/" class="back-link">← Back to Home</a>
    <div class="auth-card">
        <div class="brand">
            <div class="brand-icon">🏥</div>
            <span class="brand-name">Cure<span>Connect</span></span>
        </div>
        <h3>Create Your Account</h3>
        <p class="subtitle">Join CureConnect and start booking appointments today</p>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input type="text" id="fullName" name="fullName" placeholder="Raj Kumar" required>
                </div>
                <div class="form-group">
                    <label for="phone">Phone Number</label>
                    <input type="tel" id="phone" name="phone" placeholder="9876543210" required>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" placeholder="raj@example.com" required>
                </div>
                <div class="form-group">
                    <label for="patientType">Patient Type</label>
                    <select id="patientType" name="patientType" required>
                        <option value="OPD">OPD (Outpatient)</option>
                        <option value="IPD">IPD (Inpatient)</option>
                    </select>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" placeholder="Min. 6 characters" required minlength="6">
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Repeat password" required>
                </div>
            </div>
            <button type="submit" class="btn-submit">Create Account →</button>
        </form>

        <p class="terms">By registering, you agree to our Terms of Service and Privacy Policy.</p>
        <div class="auth-footer">Already have an account? <a href="${pageContext.request.contextPath}/login">Sign in</a></div>
    </div>
</div>
</body>
</html>
