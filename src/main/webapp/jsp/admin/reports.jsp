<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Medical Reports — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><h2>📋 All Medical Reports</h2><p>System-wide medical records</p></div>
        </div>
        <div class="page-content">
            <div class="card">
                <c:choose>
                    <c:when test="${empty reports}">
                        <div class="empty-state"><div class="empty-icon">📋</div><h3>No reports found</h3><p>Medical reports added by doctors will appear here.</p></div>
                    </c:when>
                    <c:otherwise>
                        <table>
                            <thead><tr><th>#</th><th>Title</th><th>Patient</th><th>Doctor</th><th>Specialization</th><th>Date</th><th>Diagnosis (Preview)</th></tr></thead>
                            <tbody>
                                <c:forEach var="r" items="${reports}">
                                    <tr>
                                        <td style="color:#94a3b8;">#${r.id}</td>
                                        <td><strong>${r.title}</strong></td>
                                        <td>${r.patientName}</td>
                                        <td>Dr. ${r.doctorName}</td>
                                        <td style="color:var(--teal); font-weight:600; font-size:.82rem;">${r.doctorSpecialization}</td>
                                        <td>${r.reportDate}</td>
                                        <td style="color:#64748b; font-size:.82rem; max-width:200px;">
                                            ${r.diagnosis != null && r.diagnosis.length() > 70 ? r.diagnosis.substring(0,70).concat('...') : r.diagnosis}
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
</body>
</html>
