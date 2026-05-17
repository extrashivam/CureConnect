<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Doctor — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><h2>➕ Add New Doctor</h2><p>Register a new doctor to the system</p></div>
        </div>
        <div class="page-content">
            <c:if test="${not empty error}">
                <div class="alert alert-error">⚠️ ${error}</div>
            </c:if>
            <div style="max-width:700px; margin:0 auto;">
                <div class="card">
                    <div class="card-header"><h3 class="card-title">Doctor Registration</h3></div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/add-doctor" method="post">
                            <div style="margin-bottom:24px; padding-bottom:20px; border-bottom:1px solid var(--border);">
                                <p style="font-size:0.82rem; font-weight:700; text-transform:uppercase; letter-spacing:.06em; color:var(--muted); margin-bottom:16px;">Account Information</p>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Full Name *</label>
                                        <input type="text" name="fullName" required placeholder="Dr. Arjun Sharma">
                                    </div>
                                    <div class="form-group">
                                        <label>Phone *</label>
                                        <input type="tel" name="phone" required placeholder="9876543210">
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Email *</label>
                                        <input type="email" name="email" required placeholder="doctor@hospital.com">
                                    </div>
                                    <div class="form-group">
                                        <label>Password *</label>
                                        <input type="password" name="password" required placeholder="Min. 6 characters" minlength="6">
                                    </div>
                                </div>
                            </div>

                            <div>
                                <p style="font-size:0.82rem; font-weight:700; text-transform:uppercase; letter-spacing:.06em; color:var(--muted); margin-bottom:16px;">Professional Details</p>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Specialization *</label>
                                        <select name="specializationId" required>
                                            <option value="">Select specialization</option>
                                            <option value="1">Cardiology</option>
                                            <option value="2">Neurology</option>
                                            <option value="3">Orthopedics</option>
                                            <option value="4">Dermatology</option>
                                            <option value="5">Pediatrics</option>
                                            <option value="6">General Medicine</option>
                                            <option value="7">Ophthalmology</option>
                                            <option value="8">Psychiatry</option>
                                        </select>
                                    </div>
                                    <div class="form-group">
                                        <label>Consultation Fee (₹) *</label>
                                        <input type="number" name="consultationFee" required placeholder="500" min="0">
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Qualification *</label>
                                        <input type="text" name="qualification" required placeholder="MBBS, MD - Cardiology">
                                    </div>
                                    <div class="form-group">
                                        <label>Experience (Years) *</label>
                                        <input type="number" name="experienceYears" required placeholder="5" min="0">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label>Bio / About</label>
                                    <textarea name="bio" rows="3" placeholder="Brief professional description..."></textarea>
                                </div>
                            </div>

                            <div style="display:flex; gap:12px; justify-content:flex-end; margin-top:8px;">
                                <a href="${pageContext.request.contextPath}/admin/doctors" class="btn btn-secondary">Cancel</a>
                                <button type="submit" class="btn btn-primary">Register Doctor →</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
