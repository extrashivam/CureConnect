<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>All Appointments — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .filter-tabs{display:flex;gap:8px;margin-bottom:20px;flex-wrap:wrap;}
        .filter-tab{padding:7px 18px;border-radius:100px;font-size:.82rem;font-weight:600;cursor:pointer;border:1.5px solid var(--border);background:white;color:var(--muted);transition:all .2s;}
        .filter-tab.active,.filter-tab:hover{border-color:var(--teal);color:var(--teal);background:var(--accent);}
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><h2>📅 All Appointments</h2><p>System-wide appointment management</p></div>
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
                <div class="filter-tab" onclick="filterTable('CANCELLED',this)">Cancelled</div>
            </div>
            <div class="card">
                <c:choose>
                    <c:when test="${empty appointments}">
                        <div class="empty-state"><div class="empty-icon">📅</div><h3>No appointments found</h3></div>
                    </c:when>
                    <c:otherwise>
                        <table id="apptTable">
                            <thead><tr><th>#</th><th>Patient</th><th>Doctor</th><th>Date</th><th>Time</th><th>Status</th><th>Update Status</th></tr></thead>
                            <tbody>
                                <c:forEach var="appt" items="${appointments}">
                                    <tr data-status="${appt.status}">
                                        <td style="color:#94a3b8;">#${appt.id}</td>
                                        <td><strong>${appt.patientName}</strong><br><span style="font-size:.75rem;color:#94a3b8;">${appt.patientEmail}</span></td>
                                        <td>Dr. ${appt.doctorName}<br><span style="font-size:.75rem;color:var(--teal);">${appt.doctorSpecialization}</span></td>
                                        <td>${appt.appointmentDate}</td>
                                        <td>${appt.appointmentTime}</td>
                                        <td><span class="badge ${appt.statusBadgeClass}">${appt.status}</span></td>
                                        <td>
                                            <form method="post" action="${pageContext.request.contextPath}/admin/update-appointment" style="display:flex;gap:6px;">
                                                <input type="hidden" name="appointmentId" value="${appt.id}">
                                                <select name="status" style="padding:5px 8px;font-size:.78rem;border-radius:6px;border:1px solid var(--border);">
                                                    <option value="PENDING" ${appt.status=='PENDING'?'selected':''}>Pending</option>
                                                    <option value="CONFIRMED" ${appt.status=='CONFIRMED'?'selected':''}>Confirmed</option>
                                                    <option value="COMPLETED" ${appt.status=='COMPLETED'?'selected':''}>Completed</option>
                                                    <option value="CANCELLED" ${appt.status=='CANCELLED'?'selected':''}>Cancelled</option>
                                                </select>
                                                <button class="btn btn-primary btn-sm" type="submit">Save</button>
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
    </div>
</div>
<script>
function filterTable(status,tab){
    document.querySelectorAll('.filter-tab').forEach(t=>t.classList.remove('active'));
    tab.classList.add('active');
    document.querySelectorAll('#apptTable tbody tr').forEach(row=>{
        row.style.display=(status==='ALL'||row.dataset.status===status)?'':'none';
    });
}
</script>
</body>
</html>
