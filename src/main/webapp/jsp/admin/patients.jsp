<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Patients — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><h2>👥 Patients</h2><p>All registered patients in the system</p></div>
        </div>
        <div class="page-content">
            <div class="card">
                <div class="card-header">
                    <h3 class="card-title">Patient Registry (${patients.size()} total)</h3>
                    <input type="text" placeholder="🔍 Search patients..." oninput="searchPatients(this.value)"
                           style="width:220px; padding:8px 12px; border-radius:8px; border:1px solid var(--border); font-size:0.85rem;">
                </div>
                <c:choose>
                    <c:when test="${empty patients}">
                        <div class="empty-state"><div class="empty-icon">👥</div><h3>No patients registered</h3></div>
                    </c:when>
                    <c:otherwise>
                        <table id="patientTable">
                            <thead><tr><th>#</th><th>Name</th><th>Type</th><th>Email</th><th>Phone</th><th>Registered On</th><th>Status</th></tr></thead>
                            <tbody>
                                <c:forEach var="p" items="${patients}">
                                    <tr>
                                        <td style="color:#94a3b8;">#${p.id}</td>
                                        <td>
                                            <div style="display:flex;align-items:center;gap:10px;">
                                                <div style="width:32px;height:32px;border-radius:50%;background:linear-gradient(135deg,var(--teal),#0891b2);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:.8rem;flex-shrink:0;">
                                                    ${p.fullName.substring(0,1)}
                                                </div>
                                                <strong>${p.fullName}</strong>
                                            </div>
                                        </td>
                                        <td><span class="badge" style="background:#e0f2fe;color:#0369a1;">${p.patientType != null ? p.patientType : 'OPD'}</span></td>
                                        <td>${p.email}</td>
                                        <td>${p.phone}</td>
                                        <td style="font-size:.8rem;color:#64748b;">${p.createdAt}</td>
                                        <td><span class="badge" style="${p.active ? 'background:#d1fae5;color:#065f46;' : 'background:#fee2e2;color:#991b1b;'}">${p.active ? 'Active' : 'Inactive'}</span></td>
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
function searchPatients(q) {
    q = q.toLowerCase();
    document.querySelectorAll('#patientTable tbody tr').forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
}
</script>
</body>
</html>
