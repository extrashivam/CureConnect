<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Appointments — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .filter-tabs { display:flex; gap:8px; margin-bottom:20px; flex-wrap:wrap; }
        .filter-tab { padding:7px 18px; border-radius:100px; font-size:0.82rem; font-weight:600; cursor:pointer; border:1.5px solid var(--border); background:white; color:var(--muted); transition:all 0.2s; }
        .filter-tab.active, .filter-tab:hover { border-color:var(--teal); color:var(--teal); background:var(--accent); }
        .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(0,0,0,0.5); align-items: center; justify-content: center; }
        .modal-content { background-color: #fff; padding: 24px; border-radius: 12px; width: 100%; max-width: 400px; }
        .close-btn { float: right; cursor: pointer; font-size: 1.2rem; font-weight: bold; color: var(--muted); }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>📅 My Appointments</h2>
                <p>Track and manage all your scheduled visits</p>
            </div>
            <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-primary">+ Book New</a>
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

            <div class="filter-tabs">
                <div class="filter-tab active" onclick="filterTable('ALL', this)">All</div>
                <div class="filter-tab" onclick="filterTable('PENDING', this)">Pending</div>
                <div class="filter-tab" onclick="filterTable('CONFIRMED', this)">Confirmed</div>
                <div class="filter-tab" onclick="filterTable('COMPLETED', this)">Completed</div>
                <div class="filter-tab" onclick="filterTable('CANCELLED', this)">Cancelled</div>
            </div>

            <div class="card">
                <c:choose>
                    <c:when test="${empty appointments}">
                        <div class="empty-state">
                            <div class="empty-icon">📅</div>
                            <h3>No appointments found</h3>
                            <p>You haven't booked any appointments yet. Get started today!</p>
                            <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-primary">Book First Appointment</a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table id="appointmentsTable">
                            <thead>
                                <tr>
                                    <th>#</th><th>Doctor</th><th>Specialization</th><th>Date</th><th>Time</th><th>Fee</th><th>Status</th><th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="appt" items="${appointments}" varStatus="i">
                                    <tr data-status="${appt.status}">
                                        <td style="color:#94a3b8; font-size:0.8rem;">#${appt.id}</td>
                                        <td><strong>Dr. ${appt.doctorName}</strong></td>
                                        <td>${appt.doctorSpecialization}</td>
                                        <td><strong>${appt.appointmentDate}</strong></td>
                                        <td>${appt.appointmentTime}</td>
                                        <td>₹<fmt:formatNumber value="${appt.consultationFee}" pattern="#,##0"/></td>
                                        <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                        <td>
                                            <c:if test="${appt.status == 'PENDING' || appt.status == 'CONFIRMED'}">
                                                <div style="display:flex; gap:6px;">
                                                    <button type="button" class="btn btn-secondary btn-sm" onclick="openRescheduleModal(${appt.id}, ${appt.doctorId}, '${appt.appointmentDate}', '${appt.appointmentTime}')">Reschedule</button>
                                                    <form method="post" action="${pageContext.request.contextPath}/patient/cancel" style="display:inline;">
                                                        <input type="hidden" name="appointmentId" value="${appt.id}">
                                                        <button type="submit" class="btn btn-danger btn-sm">Cancel</button>
                                                    </form>
                                                </div>
                                            </c:if>
                                            <c:if test="${appt.status == 'COMPLETED' || appt.status == 'CANCELLED'}">
                                                <span style="color:#94a3b8; font-size:0.8rem;">No action</span>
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

<!-- Reschedule Modal -->
<div id="rescheduleModal" class="modal">
    <div class="modal-content">
        <span class="close-btn" onclick="closeRescheduleModal()">&times;</span>
        <h3 style="margin-bottom: 20px;">Reschedule Appointment</h3>
        <form id="rescheduleForm" method="post" action="${pageContext.request.contextPath}/patient/reschedule">
            <input type="hidden" name="appointmentId" id="reschApptId">
            <input type="hidden" name="doctorId" id="reschDocId">
            <div class="form-group" style="margin-bottom: 15px;">
                <label for="newDate" style="display:block; margin-bottom:5px; font-size:0.9rem; font-weight:600;">New Date *</label>
                <input type="date" name="newDate" id="newDate" required class="form-control" style="width:100%; padding:8px; border:1px solid #ccc; border-radius:6px;">
            </div>
            <div class="form-group" style="margin-bottom: 20px;">
                <label for="newTime" style="display:block; margin-bottom:5px; font-size:0.9rem; font-weight:600;">New Time *</label>
                <input type="time" name="newTime" id="newTime" required class="form-control" style="width:100%; padding:8px; border:1px solid #ccc; border-radius:6px;">
            </div>
            <button type="submit" class="btn btn-primary" style="width: 100%;">Confirm Reschedule</button>
        </form>
    </div>
</div>

<script>
function filterTable(status, tab) {
    document.querySelectorAll('.filter-tab').forEach(t => t.classList.remove('active'));
    tab.classList.add('active');
    document.querySelectorAll('#appointmentsTable tbody tr').forEach(row => {
        row.style.display = (status === 'ALL' || row.dataset.status === status) ? '' : 'none';
    });
}

function openRescheduleModal(apptId, docId, oldDate, oldTime) {
    document.getElementById('reschApptId').value = apptId;
    document.getElementById('reschDocId').value = docId;
    document.getElementById('newDate').value = oldDate;
    document.getElementById('newTime').value = oldTime.substring(0, 5); // HTML time input needs HH:mm
    document.getElementById('rescheduleModal').style.display = 'flex';
}

function closeRescheduleModal() {
    document.getElementById('rescheduleModal').style.display = 'none';
}
</script>
</body>
</html>
