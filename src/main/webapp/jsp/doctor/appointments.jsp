<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Appointments — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .filter-tabs { display:flex; gap:8px; margin-bottom:20px; }
        .filter-tab { padding:7px 18px; border-radius:100px; font-size:0.82rem; font-weight:600; cursor:pointer; border:1.5px solid var(--border); background:white; color:var(--muted); transition:all 0.2s; }
        .filter-tab.active, .filter-tab:hover { border-color:var(--teal); color:var(--teal); background:var(--accent); }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>📅 Patient Appointments</h2>
                <p>Manage and update appointment statuses</p>
            </div>
        </div>
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <div class="filter-tabs">
                <div class="filter-tab active" onclick="filterTable('ALL',this)">All</div>
                <div class="filter-tab" onclick="filterTable('PENDING',this)">Pending</div>
                <div class="filter-tab" onclick="filterTable('CONFIRMED',this)">Confirmed</div>
                <div class="filter-tab" onclick="filterTable('COMPLETED',this)">Completed</div>
            </div>

            <div class="card">
                <c:choose>
                    <c:when test="${empty appointments}">
                        <div class="empty-state">
                            <div class="empty-icon">📅</div>
                            <h3>No appointments yet</h3>
                            <p>Appointments booked by patients will appear here.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table id="apptTable">
                            <thead>
                                <tr><th>#</th><th>Patient</th><th>Contact</th><th>Date</th><th>Time</th><th>Reason</th><th>Status</th><th>Actions</th></tr>
                            </thead>
                            <tbody>
                                <c:forEach var="appt" items="${appointments}">
                                    <tr data-status="${appt.status}">
                                        <td style="color:#94a3b8;">#${appt.id}</td>
                                        <td><strong>${appt.patientName}</strong></td>
                                        <td style="font-size:0.8rem; color:#64748b;">${appt.patientPhone}<br>${appt.patientEmail}</td>
                                        <td><strong>${appt.appointmentDate}</strong></td>
                                        <td>${appt.appointmentTime}</td>
                                        <td style="max-width:160px; font-size:0.82rem; color:#475569;">${appt.reason}</td>
                                        <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                        <td style="white-space:nowrap;">
                                            <c:if test="${appt.status == 'PENDING'}">
                                                <form method="post" action="${pageContext.request.contextPath}/doctor/update-status" style="display:inline;">
                                                    <input type="hidden" name="appointmentId" value="${appt.id}">
                                                    <input type="hidden" name="status" value="CONFIRMED">
                                                    <button class="btn btn-success btn-sm" type="submit">Confirm</button>
                                                </form>
                                                <form method="post" action="${pageContext.request.contextPath}/doctor/update-status" style="display:inline;">
                                                    <input type="hidden" name="appointmentId" value="${appt.id}">
                                                    <input type="hidden" name="status" value="CANCELLED">
                                                    <button class="btn btn-danger btn-sm" type="submit">Cancel</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${appt.status == 'CONFIRMED'}">
                                                <a href="${pageContext.request.contextPath}/doctor/add-report?appointmentId=${appt.id}" class="btn btn-primary btn-sm">+ Report</a>
                                            </c:if>
                                            <c:if test="${appt.status == 'COMPLETED' || appt.status == 'CANCELLED'}">
                                                <span style="color:#94a3b8; font-size:0.78rem;">Closed</span>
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
    </div>
</div>
<script>
function filterTable(status, tab) {
    document.querySelectorAll('.filter-tab').forEach(t => t.classList.remove('active'));
    tab.classList.add('active');
    document.querySelectorAll('#apptTable tbody tr').forEach(row => {
        row.style.display = (status === 'ALL' || row.dataset.status === status) ? '' : 'none';
    });
}
</script>
</body>
</html>
