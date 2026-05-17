<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("user") != null) {
        String role = (String) session.getAttribute("userRole");
        if ("ADMIN".equals(role)) response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        else if ("DOCTOR".equals(role)) response.sendRedirect(request.getContextPath() + "/doctor/dashboard");
        else response.sendRedirect(request.getContextPath() + "/patient/dashboard");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CureConnect — Modern Healthcare Scheduling</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=DM+Sans:ital,wght@0,300;0,400;0,500;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        :root {
            --teal: #0d9488;
            --teal-light: #14b8a6;
            --teal-dark: #0f766e;
            --navy: #0f172a;
            --slate: #1e293b;
            --muted: #64748b;
            --bg: #f8fafc;
            --white: #ffffff;
            --accent: #f0fdfa;
            --border: #e2e8f0;
            --card-shadow: 0 4px 6px -1px rgba(0,0,0,0.07), 0 2px 4px -2px rgba(0,0,0,0.07);
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--navy); }
        h1, h2, h3, h4 { font-family: 'Sora', sans-serif; }

        /* NAV */
        nav {
            position: fixed; top: 0; width: 100%; z-index: 100;
            background: rgba(255,255,255,0.92); backdrop-filter: blur(12px);
            border-bottom: 1px solid var(--border);
            padding: 0 5%;
            display: flex; align-items: center; justify-content: space-between; height: 68px;
        }
        .logo { display: flex; align-items: center; gap: 10px; text-decoration: none; }
        .logo-icon {
            width: 38px; height: 38px; background: var(--teal); border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
        }
        .logo-icon svg { width: 22px; height: 22px; fill: white; }
        .logo-text { font-family: 'Sora', sans-serif; font-weight: 700; font-size: 1.3rem; color: var(--navy); }
        .logo-text span { color: var(--teal); }
        .nav-links { display: flex; gap: 32px; list-style: none; }
        .nav-links a { color: var(--muted); text-decoration: none; font-weight: 500; font-size: 0.9rem; transition: color 0.2s; }
        .nav-links a:hover { color: var(--teal); }
        .nav-cta { display: flex; gap: 12px; align-items: center; }
        .btn { padding: 10px 22px; border-radius: 8px; font-weight: 600; font-size: 0.9rem; text-decoration: none; transition: all 0.2s; cursor: pointer; border: none; display: inline-flex; align-items: center; gap: 8px; }
        .btn-outline { border: 1.5px solid var(--border); color: var(--navy); background: transparent; }
        .btn-outline:hover { border-color: var(--teal); color: var(--teal); }
        .btn-primary { background: var(--teal); color: white; }
        .btn-primary:hover { background: var(--teal-dark); transform: translateY(-1px); box-shadow: 0 4px 12px rgba(13,148,136,0.35); }

        /* HERO */
        .hero {
            min-height: 100vh; padding: 68px 5% 0;
            display: grid; grid-template-columns: 1fr 1fr; align-items: center; gap: 60px;
            max-width: 1280px; margin: 0 auto;
        }
        .hero-badge {
            display: inline-flex; align-items: center; gap: 8px;
            background: var(--accent); color: var(--teal-dark); border: 1px solid #99f6e4;
            padding: 6px 14px; border-radius: 100px; font-size: 0.8rem; font-weight: 600; margin-bottom: 24px;
        }
        .hero-badge::before { content: ''; width: 8px; height: 8px; background: var(--teal); border-radius: 50%; animation: pulse 1.5s infinite; }
        @keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: 0.4; } }
        .hero h1 { font-size: clamp(2.4rem, 5vw, 3.8rem); font-weight: 800; line-height: 1.1; margin-bottom: 20px; }
        .hero h1 .highlight {
            background: linear-gradient(135deg, var(--teal), #06b6d4);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
        }
        .hero p { font-size: 1.1rem; color: var(--muted); line-height: 1.7; margin-bottom: 36px; max-width: 480px; }
        .hero-actions { display: flex; gap: 16px; flex-wrap: wrap; }
        .btn-large { padding: 14px 28px; font-size: 1rem; border-radius: 10px; }
        .hero-stats { display: flex; gap: 32px; margin-top: 48px; padding-top: 36px; border-top: 1px solid var(--border); }
        .stat-item { }
        .stat-num { font-family: 'Sora', sans-serif; font-size: 1.8rem; font-weight: 800; color: var(--navy); }
        .stat-label { font-size: 0.8rem; color: var(--muted); font-weight: 500; }

        /* HERO VISUAL */
        .hero-visual { position: relative; }
        .hero-card {
            background: white; border-radius: 20px; padding: 28px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.12); position: relative; overflow: hidden;
        }
        .hero-card::before {
            content: ''; position: absolute; top: 0; left: 0; right: 0; height: 4px;
            background: linear-gradient(90deg, var(--teal), #06b6d4);
        }
        .card-header { display: flex; align-items: center; gap: 12px; margin-bottom: 24px; }
        .avatar { width: 48px; height: 48px; border-radius: 50%; background: linear-gradient(135deg, var(--teal), #06b6d4); display: flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: 1.1rem; }
        .doc-info .name { font-weight: 700; font-size: 1rem; color: var(--navy); }
        .doc-info .spec { font-size: 0.8rem; color: var(--muted); }
        .slot-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin-top: 16px; }
        .slot { padding: 8px; text-align: center; border-radius: 8px; font-size: 0.78rem; font-weight: 600; cursor: pointer; transition: all 0.2s; }
        .slot-free { background: var(--accent); color: var(--teal-dark); border: 1px solid #99f6e4; }
        .slot-free:hover { background: var(--teal); color: white; }
        .slot-booked { background: #f1f5f9; color: #94a3b8; text-decoration: line-through; }
        .slot-selected { background: var(--teal); color: white; }
        .floating-badge {
            position: absolute; background: white; border-radius: 12px; padding: 12px 16px;
            box-shadow: 0 8px 24px rgba(0,0,0,0.12); display: flex; align-items: center; gap: 10px;
        }
        .fb-icon { width: 36px; height: 36px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
        .fb-text .fb-title { font-weight: 700; font-size: 0.85rem; color: var(--navy); }
        .fb-text .fb-sub { font-size: 0.72rem; color: var(--muted); }
        .badge-1 { top: -20px; right: -20px; }
        .badge-2 { bottom: -20px; left: -20px; }

        /* FEATURES */
        .features { padding: 100px 5%; max-width: 1280px; margin: 0 auto; }
        .section-label { font-size: 0.8rem; font-weight: 700; letter-spacing: 0.12em; text-transform: uppercase; color: var(--teal); margin-bottom: 12px; }
        .section-title { font-size: clamp(1.8rem, 3vw, 2.6rem); font-weight: 800; margin-bottom: 16px; }
        .section-sub { color: var(--muted); font-size: 1rem; max-width: 520px; line-height: 1.7; margin-bottom: 60px; }
        .features-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 28px; }
        .feature-card {
            background: white; border-radius: 16px; padding: 32px 28px;
            border: 1px solid var(--border); transition: all 0.3s;
        }
        .feature-card:hover { border-color: var(--teal-light); transform: translateY(-4px); box-shadow: 0 12px 40px rgba(13,148,136,0.1); }
        .feature-icon {
            width: 52px; height: 52px; border-radius: 12px; margin-bottom: 20px;
            display: flex; align-items: center; justify-content: center; font-size: 1.6rem;
        }
        .feature-card h3 { font-size: 1.05rem; font-weight: 700; margin-bottom: 10px; }
        .feature-card p { color: var(--muted); font-size: 0.9rem; line-height: 1.6; }

        /* SPECIALIZATIONS */
        .specs { padding: 80px 5%; background: var(--navy); }
        .specs-inner { max-width: 1280px; margin: 0 auto; }
        .specs .section-label { color: #5eead4; }
        .specs .section-title { color: white; }
        .specs .section-sub { color: #94a3b8; }
        .specs-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; }
        .spec-card {
            background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1);
            border-radius: 14px; padding: 24px 20px; text-align: center; cursor: pointer;
            transition: all 0.3s; text-decoration: none;
        }
        .spec-card:hover { background: rgba(20,184,166,0.15); border-color: var(--teal-light); transform: translateY(-2px); }
        .spec-emoji { font-size: 2rem; margin-bottom: 10px; }
        .spec-name { color: white; font-weight: 600; font-size: 0.9rem; }

        /* CTA */
        .cta-section {
            padding: 100px 5%; text-align: center;
            background: linear-gradient(135deg, var(--teal) 0%, #0891b2 100%);
        }
        .cta-section h2 { font-size: clamp(1.8rem, 3vw, 2.6rem); font-weight: 800; color: white; margin-bottom: 16px; }
        .cta-section p { color: rgba(255,255,255,0.8); font-size: 1rem; margin-bottom: 36px; }
        .btn-white { background: white; color: var(--teal-dark); }
        .btn-white:hover { background: var(--accent); transform: translateY(-2px); }

        /* FOOTER */
        footer { background: var(--navy); color: #94a3b8; padding: 40px 5%; text-align: center; }
        footer .logo-text { color: white; margin-bottom: 8px; font-size: 1.1rem; }
        footer p { font-size: 0.85rem; }

        @media (max-width: 768px) {
            .hero { grid-template-columns: 1fr; padding-top: 100px; }
            .hero-visual { display: none; }
            .features-grid { grid-template-columns: 1fr; }
            .specs-grid { grid-template-columns: repeat(2, 1fr); }
            .nav-links { display: none; }
        }
    </style>
</head>
<body>

<!-- NAVIGATION -->
<nav>
    <a href="${pageContext.request.contextPath}/" class="logo">
        <div class="logo-icon">
            <svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-1 14H9V8h2v8zm4 0h-2V8h2v8z"/><path d="M11 6h2v2h-2zm0 10h2v2h-2z"/><rect x="11" y="8" width="2" height="8"/><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z"/></svg>
        </div>
        <span class="logo-text">Cure<span>Connect</span></span>
    </a>
    <ul class="nav-links">
        <li><a href="#features">Features</a></li>
        <li><a href="#specializations">Specializations</a></li>
        <li><a href="#about">About</a></li>
    </ul>
    <div class="nav-cta">
        <a href="${pageContext.request.contextPath}/login" class="btn btn-outline">Login</a>
        <a href="${pageContext.request.contextPath}/register" class="btn btn-primary">Get Started →</a>
    </div>
</nav>

<!-- HERO -->
<section style="background: white;">
<div class="hero">
    <div class="hero-content">
        <div class="hero-badge">🏥 Trusted Healthcare Platform</div>
        <h1>Book Appointments<br>with <span class="highlight">Top Doctors</span><br>Instantly</h1>
        <p>CureConnect brings you seamless doctor scheduling, real-time availability tracking, and secure medical records — all in one modern platform.</p>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-large">Book Appointment →</a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline btn-large">Sign In</a>
        </div>
        <div class="hero-stats">
            <div class="stat-item">
                <div class="stat-num">50+</div>
                <div class="stat-label">Expert Doctors</div>
            </div>
            <div class="stat-item">
                <div class="stat-num">8</div>
                <div class="stat-label">Specializations</div>
            </div>
            <div class="stat-item">
                <div class="stat-num">24/7</div>
                <div class="stat-label">Online Booking</div>
            </div>
        </div>
    </div>
    <div class="hero-visual">
        <div class="floating-badge badge-1">
            <div class="fb-icon" style="background:#f0fdf4;">✅</div>
            <div class="fb-text">
                <div class="fb-title">Appointment Confirmed</div>
                <div class="fb-sub">Dr. Arjun Sharma · Tomorrow 10:00 AM</div>
            </div>
        </div>
        <div class="hero-card">
            <div class="card-header">
                <div class="avatar">AS</div>
                <div class="doc-info">
                    <div class="name">Dr. Arjun Sharma</div>
                    <div class="spec">Cardiologist · ⭐ 4.8 (124 reviews)</div>
                </div>
            </div>
            <div style="font-size:0.82rem; color: var(--muted); font-weight:600; margin-bottom:10px;">AVAILABLE SLOTS — MON, JAN 13</div>
            <div class="slot-grid">
                <div class="slot slot-booked">09:00</div>
                <div class="slot slot-free">09:30</div>
                <div class="slot slot-selected">10:00</div>
                <div class="slot slot-free">10:30</div>
                <div class="slot slot-booked">11:00</div>
                <div class="slot slot-free">11:30</div>
                <div class="slot slot-free">14:00</div>
                <div class="slot slot-booked">14:30</div>
                <div class="slot slot-free">15:00</div>
            </div>
            <div style="margin-top:20px; padding:12px; background:var(--accent); border-radius:10px; display:flex; justify-content:space-between; align-items:center;">
                <div>
                    <div style="font-weight:700; font-size:0.9rem; color:var(--navy);">Consultation Fee</div>
                    <div style="font-size:0.8rem; color:var(--muted);">Online · 30 min session</div>
                </div>
                <div style="font-family:'Sora',sans-serif; font-weight:800; color:var(--teal); font-size:1.2rem;">₹800</div>
            </div>
        </div>
        <div class="floating-badge badge-2">
            <div class="fb-icon" style="background:#fef3c7;">📋</div>
            <div class="fb-text">
                <div class="fb-title">Report Ready</div>
                <div class="fb-sub">Blood Test Results Available</div>
            </div>
        </div>
    </div>
</div>
</section>

<!-- FEATURES -->
<section class="features" id="features">
    <div class="section-label">Why CureConnect</div>
    <h2 class="section-title">Everything You Need for<br>Modern Healthcare</h2>
    <p class="section-sub">From booking to diagnosis, we've built a complete ecosystem that connects patients with doctors seamlessly.</p>
    <div class="features-grid">
        <div class="feature-card">
            <div class="feature-icon" style="background:#f0fdf4;">📅</div>
            <h3>Smart Appointment Booking</h3>
            <p>Book appointments in seconds. View real-time doctor availability and choose slots that fit your schedule.</p>
        </div>
        <div class="feature-card">
            <div class="feature-icon" style="background:#f0fdfa;">🔔</div>
            <h3>Instant Confirmations</h3>
            <p>Get immediate booking confirmations and track your appointment status from pending to completed.</p>
        </div>
        <div class="feature-card">
            <div class="feature-icon" style="background:#fff7ed;">📁</div>
            <h3>Digital Medical Records</h3>
            <p>Access your prescriptions, diagnoses, and test reports anytime. Your health history in one secure place.</p>
        </div>
        <div class="feature-card">
            <div class="feature-icon" style="background:#fdf4ff;">👨‍⚕️</div>
            <h3>Doctor Availability Tracking</h3>
            <p>Doctors set weekly schedules; patients see live availability. No more phone tag or waiting on hold.</p>
        </div>
        <div class="feature-card">
            <div class="feature-icon" style="background:#eff6ff;">🔒</div>
            <h3>Secure & Private</h3>
            <p>Your medical data is encrypted and private. We follow strict healthcare data protection standards.</p>
        </div>
        <div class="feature-card">
            <div class="feature-icon" style="background:#f0fdf4;">📊</div>
            <h3>Admin Dashboard</h3>
            <p>Hospital administrators get complete oversight — manage doctors, appointments, and patient records centrally.</p>
        </div>
    </div>
</section>

<!-- SPECIALIZATIONS -->
<section class="specs" id="specializations">
    <div class="specs-inner">
        <div class="section-label">Medical Expertise</div>
        <h2 class="section-title">8 Specializations,<br>All Under One Roof</h2>
        <p class="section-sub" style="margin-bottom:48px;">Find the right specialist for every health concern. Our curated network covers all major medical disciplines.</p>
        <div class="specs-grid">
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">❤️</div>
                <div class="spec-name">Cardiology</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">🧠</div>
                <div class="spec-name">Neurology</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">🦴</div>
                <div class="spec-name">Orthopedics</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">🌿</div>
                <div class="spec-name">Dermatology</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">👶</div>
                <div class="spec-name">Pediatrics</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">🩺</div>
                <div class="spec-name">General Medicine</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">👁️</div>
                <div class="spec-name">Ophthalmology</div>
            </a>
            <a href="${pageContext.request.contextPath}/register" class="spec-card">
                <div class="spec-emoji">🧘</div>
                <div class="spec-name">Psychiatry</div>
            </a>
        </div>
    </div>
</section>

<!-- CTA -->
<section class="cta-section">
    <h2>Start Your Healthcare Journey Today</h2>
    <p>Join thousands of patients who trust CureConnect for their healthcare needs.</p>
    <a href="${pageContext.request.contextPath}/register" class="btn btn-white btn-large">Create Free Account →</a>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo-text">Cure<span style="color:#5eead4;">Connect</span></div>
    <p style="margin-top:8px;">© 2025 CureConnect. Hospital Appointment System — Built with Java, JSP/Servlets & MySQL</p>
</footer>

</body>
</html>
