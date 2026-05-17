<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Dashboard — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>👋 Welcome back, ${sessionScope.userName}</h2>
                <p>Here's your health overview for today</p>
            </div>
            <div class="topbar-right">
                <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-primary">+ Book Appointment</a>
            </div>
        </div>

        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.errorMessage}">
                <div class="alert alert-error">⚠️ ${sessionScope.errorMessage}</div>
                <c:remove var="errorMessage" scope="session"/>
            </c:if>

            <!-- STAT CARDS -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon" style="background:#f0fdfa;">📅</div>
                    <div class="stat-info">
                        <div class="stat-number">${upcomingCount}</div>
                        <div class="stat-label">Upcoming Appointments</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#dbeafe;">✅</div>
                    <div class="stat-info">
                        <div class="stat-number">${completedCount}</div>
                        <div class="stat-label">Completed Visits</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fef3c7;">📋</div>
                    <div class="stat-info">
                        <div class="stat-number">${reportCount}</div>
                        <div class="stat-label">Medical Reports</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background:#fdf4ff;">👨‍⚕️</div>
                    <div class="stat-info">
                        <div class="stat-number">${totalDoctors}</div>
                        <div class="stat-label">Available Doctors</div>
                    </div>
                </div>
            </div>

            <!-- RECENT APPOINTMENTS -->
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">Recent Appointments</h3>
                    <a href="${pageContext.request.contextPath}/patient/appointments" class="btn btn-outline btn-sm">View All</a>
                </div>
                <div class="card-body" style="padding:0;">
                    <c:choose>
                        <c:when test="${empty appointments}">
                            <div class="empty-state">
                                <div class="empty-icon">📅</div>
                                <h3>No appointments yet</h3>
                                <p>Book your first appointment with one of our expert doctors.</p>
                                <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-primary">Book Now</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <table>
                                <thead>
                                    <tr>
                                        <th>Doctor</th>
                                        <th>Specialization</th>
                                        <th>Date & Time</th>
                                        <th>Fee</th>
                                        <th>Status</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="appt" items="${appointments}">
                                        <tr>
                                            <td><strong>Dr. ${appt.doctorName}</strong></td>
                                            <td>${appt.doctorSpecialization}</td>
                                            <td>
                                                <div style="font-weight:600;">${appt.appointmentDate}</div>
                                                <div style="font-size:0.78rem; color:#64748b;">${appt.appointmentTime}</div>
                                            </td>
                                            <td>₹<fmt:formatNumber value="${appt.consultationFee}" pattern="#,##0"/></td>
                                            <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                            <td>
                                                <c:if test="${appt.status == 'PENDING' || appt.status == 'CONFIRMED'}">
                                                    <form method="post" action="${pageContext.request.contextPath}/patient/cancel" style="display:inline;">
                                                        <input type="hidden" name="appointmentId" value="${appt.id}">
                                                        <button type="submit" class="btn btn-danger btn-sm">Cancel</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${appt.status == 'COMPLETED' || appt.status == 'CANCELLED'}">
                                                    <span style="color:#94a3b8; font-size:0.8rem;">—</span>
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

            <!-- QUICK ACTIONS -->
            <div style="display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-top:24px;">
                <div class="card">
                    <div class="card-body" style="text-align:center; padding:32px;">
                        <div style="font-size:2.5rem; margin-bottom:12px;">🔍</div>
                        <h3 style="font-size:1rem; margin-bottom:8px;">Find a Doctor</h3>
                        <p style="color:#64748b; font-size:0.85rem; margin-bottom:20px;">Browse our network of specialists by specialization and availability.</p>
                        <a href="${pageContext.request.contextPath}/patient/doctors" class="btn btn-outline">Browse Doctors</a>
                    </div>
                </div>
                <div class="card">
                    <div class="card-body" style="text-align:center; padding:32px;">
                        <div style="font-size:2.5rem; margin-bottom:12px;">📁</div>
                        <h3 style="font-size:1rem; margin-bottom:8px;">Medical History</h3>
                        <p style="color:#64748b; font-size:0.85rem; margin-bottom:20px;">Access all your prescriptions, diagnoses, and test reports securely.</p>
                        <a href="${pageContext.request.contextPath}/patient/reports" class="btn btn-outline">View Reports</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
