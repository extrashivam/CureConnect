<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .status-bar { display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-bottom:24px; }
        .status-bar-item { background:white; border-radius:10px; padding:16px; border:1px solid var(--border); text-align:center; }
        .status-bar-item .num { font-family:'Sora',sans-serif; font-size:1.5rem; font-weight:800; }
        .status-bar-item .lbl { font-size:0.75rem; color:var(--muted); margin-top:2px; }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>⚙️ Admin Dashboard</h2>
                <p>System overview and management</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin/add-doctor" class="btn btn-primary">+ Add Doctor</a>
        </div>
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <!-- Main Stats -->
            <div class="stats-grid" style="margin-bottom:20px;">
                <div class="stat-card">
                    <div class="stat-icon" style="background:#f0fdfa;">👨‍⚕️</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalDoctors}</div>
                        <div class="stat-label">Total Doctors</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#dbeafe;">👥</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalPatients}</div>
                        <div class="stat-label">Registered Patients</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fef3c7;">📅</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalAppointments}</div>
                        <div class="stat-label">Total Appointments</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fdf4ff;">📋</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalReports}</div>
                        <div class="stat-label">Medical Reports</div>
                    </div>
                </div>
            </div>

            <!-- Appointment Status Breakdown -->
            <div class="status-bar" style="margin-bottom:28px;">
                <div class="status-bar-item">
                    <div class="num" style="color:#92400e;">${pendingCount}</div>
                    <div class="lbl">⏳ Pending</div>
                </div>
                <div class="status-bar-item">
                    <div class="num" style="color:#065f46;">${confirmedCount}</div>
                    <div class="lbl">✅ Confirmed</div>
                </div>
                <div class="status-bar-item">
                    <div class="num" style="color:#1e40af;">${completedCount}</div>
                    <div class="lbl">🏁 Completed</div>
                </div>
                <div class="status-bar-item">
                    <div class="num" style="color:#991b1b;">${cancelledCount}</div>
                    <div class="lbl">❌ Cancelled</div>
                </div>
            </div>

            <!-- Recent Appointments -->
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">Recent Appointments</h3>
                    <a href="${pageContext.request.contextPath}/admin/appointments" class="btn btn-outline btn-sm">View All</a>
                </div>
                <div class="card-body" style="padding:0;">
                    <c:choose>
                        <c:when test="${empty recentAppointments}">
                            <div class="empty-state"><div class="empty-icon">📅</div><h3>No appointments yet</h3></div>
                        </c:when>
                        <c:otherwise>
                            <table>
                                <thead>
                                    <tr><th>#</th><th>Patient</th><th>Doctor</th><th>Specialization</th><th>Date & Time</th><th>Status</th><th>Action</th></tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="appt" items="${recentAppointments}">
                                        <tr>
                                            <td style="color:#94a3b8;">#${appt.id}</td>
                                            <td><strong>${appt.patientName}</strong></td>
                                            <td>Dr. ${appt.doctorName}</td>
                                            <td>${appt.doctorSpecialization}</td>
                                            <td>${appt.appointmentDate}<br><span style="font-size:0.75rem;color:#94a3b8;">${appt.appointmentTime}</span></td>
                                            <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                            <td>
                                                <form method="post" action="${pageContext.request.contextPath}/admin/update-appointment" style="display:flex; gap:4px;">
                                                    <input type="hidden" name="appointmentId" value="${appt.id}">
                                                    <select name="status" style="padding:5px 8px; font-size:0.78rem; border-radius:6px; border:1px solid var(--border);">
                                                        <option value="PENDING" ${appt.status=='PENDING'?'selected':''}>Pending</option>
                                                        <option value="CONFIRMED" ${appt.status=='CONFIRMED'?'selected':''}>Confirmed</option>
                                                        <option value="COMPLETED" ${appt.status=='COMPLETED'?'selected':''}>Completed</option>
                                                        <option value="CANCELLED" ${appt.status=='CANCELLED'?'selected':''}>Cancelled</option>
                                                    </select>
                                                    <button class="btn btn-primary btn-sm" type="submit">Update</button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Quick Links -->
            <div style="display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-top:24px;">
                <a href="${pageContext.request.contextPath}/admin/doctors" class="card" style="text-decoration:none; display:block; padding:20px; text-align:center; transition:all 0.2s;">
                    <div style="font-size:2rem; margin-bottom:8px;">👨‍⚕️</div>
                    <div style="font-weight:700; color:var(--navy);">Manage Doctors</div>
                    <div style="font-size:0.8rem; color:var(--muted); margin-top:4px;">${totalDoctors} registered</div>
                </a>
                <a href="${pageContext.request.contextPath}/admin/patients" class="card" style="text-decoration:none; display:block; padding:20px; text-align:center; transition:all 0.2s;">
                    <div style="font-size:2rem; margin-bottom:8px;">👥</div>
                    <div style="font-weight:700; color:var(--navy);">Manage Patients</div>
                    <div style="font-size:0.8rem; color:var(--muted); margin-top:4px;">${totalPatients} registered</div>
                </a>
                <a href="${pageContext.request.contextPath}/admin/reports" class="card" style="text-decoration:none; display:block; padding:20px; text-align:center; transition:all 0.2s;">
                    <div style="font-size:2rem; margin-bottom:8px;">📋</div>
                    <div style="font-weight:700; color:var(--navy);">Medical Reports</div>
                    <div style="font-size:0.8rem; color:var(--muted); margin-top:4px;">${totalReports} total</div>
                </a>
            </div>
        </div>
    </div>
</div>
</body>
</html>
