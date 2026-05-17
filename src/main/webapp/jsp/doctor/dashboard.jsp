<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Doctor Dashboard — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>🩺 Doctor Dashboard</h2>
                <p>Welcome back, Dr. ${sessionScope.userName}</p>
            </div>
            <a href="${pageContext.request.contextPath}/doctor/add-report" class="btn btn-primary">+ Add Report</a>
        </div>
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon" style="background:#f0fdfa;">📅</div>
                    <div class="stat-info">
                        <div class="stat-number">${todayCount}</div>
                        <div class="stat-label">Today's Appointments</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fef3c7;">⏳</div>
                    <div class="stat-info">
                        <div class="stat-number">${pendingCount}</div>
                        <div class="stat-label">Pending Confirmations</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#dbeafe;">📊</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalAppointments}</div>
                        <div class="stat-label">Total Appointments</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fdf4ff;">📋</div>
                    <div class="stat-info">
                        <div class="stat-number">${reportCount}</div>
                        <div class="stat-label">Reports Written</div>
                    </div>
                </div>
            </div>

            <div style="display:grid; grid-template-columns:2fr 1fr; gap:24px;">
                <!-- Recent Appointments -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Upcoming Appointments</h3>
                        <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-outline btn-sm">View All</a>
                    </div>
                    <div class="card-body" style="padding:0;">
                        <c:choose>
                            <c:when test="${empty appointments}">
                                <div class="empty-state"><div class="empty-icon">📅</div><h3>No appointments</h3></div>
                            </c:when>
                            <c:otherwise>
                                <table>
                                    <thead><tr><th>Patient</th><th>Date & Time</th><th>Status</th><th>Action</th></tr></thead>
                                    <tbody>
                                        <c:forEach var="appt" items="${appointments}">
                                            <tr>
                                                <td><strong>${appt.patientName}</strong><br><span style="font-size:0.75rem;color:#94a3b8;">${appt.patientPhone}</span></td>
                                                <td>${appt.appointmentDate}<br><span style="font-size:0.78rem;color:#64748b;">${appt.appointmentTime}</span></td>
                                                <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                                <td>
                                                    <c:if test="${appt.status == 'PENDING'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/doctor/update-status" style="display:inline;">
                                                            <input type="hidden" name="appointmentId" value="${appt.id}">
                                                            <input type="hidden" name="status" value="CONFIRMED">
                                                            <button class="btn btn-success btn-sm" type="submit">Confirm</button>
                                                        </form>
                                                    </c:if>
                                                    <c:if test="${appt.status == 'CONFIRMED'}">
                                                        <a href="${pageContext.request.contextPath}/doctor/add-report?appointmentId=${appt.id}" class="btn btn-primary btn-sm">Add Report</a>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Doctor Profile Card -->
                <div class="card">
                    <div class="card-header"><h3 class="card-title">My Profile</h3></div>
                    <div class="card-body" style="text-align:center;">
                        <c:if test="${not empty doctor}">
                            <div class="doc-avatar" style="margin:0 auto 16px;">Dr</div>
                            <h3 style="font-size:1rem; margin-bottom:4px;">Dr. ${doctor.fullName}</h3>
                            <p style="color:var(--teal); font-weight:600; font-size:0.88rem; margin-bottom:4px;">${doctor.specializationName}</p>
                            <p style="color:#64748b; font-size:0.8rem; margin-bottom:16px;">${doctor.qualification}</p>
                            <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px; text-align:center;">
                                <div style="background:#f8fafc; border-radius:10px; padding:12px;">
                                    <div style="font-family:'Sora',sans-serif; font-weight:800; font-size:1.3rem;">${doctor.experienceYears}</div>
                                    <div style="font-size:0.72rem; color:#64748b;">Years Exp.</div>
                                </div>
                                <div style="background:#f8fafc; border-radius:10px; padding:12px;">
                                    <div style="font-family:'Sora',sans-serif; font-weight:800; font-size:1.3rem;">⭐${doctor.rating}</div>
                                    <div style="font-size:0.72rem; color:#64748b;">Rating</div>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/doctor/availability" class="btn btn-outline" style="width:100%; justify-content:center; margin-top:16px;">🕒 Manage Availability</a>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
