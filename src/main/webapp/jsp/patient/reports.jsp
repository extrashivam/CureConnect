<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Medical Reports — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .report-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(320px,1fr)); gap:20px; }
        .report-card { background:white; border:1px solid var(--border); border-radius:14px; overflow:hidden; transition:all 0.2s; }
        .report-card:hover { border-color:var(--teal-light); box-shadow:0 6px 24px rgba(13,148,136,0.1); }
        .report-card-top { padding:20px; border-bottom:1px solid #f1f5f9; display:flex; align-items:center; gap:14px; }
        .report-icon { width:44px; height:44px; border-radius:10px; background:#dbeafe; display:flex; align-items:center; justify-content:center; font-size:1.3rem; flex-shrink:0; }
        .report-card-body { padding:20px; }
        .report-meta { font-size:0.8rem; color:var(--muted); margin-bottom:10px; }
        .report-section { margin-bottom:14px; }
        .report-section h4 { font-size:0.75rem; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); margin-bottom:5px; }
        .report-section p { font-size:0.88rem; color:var(--navy); line-height:1.5; }
        .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.5); z-index:200; align-items:center; justify-content:center; }
        .modal-overlay.open { display:flex; }
        .modal { background:white; border-radius:16px; padding:32px; max-width:560px; width:90%; max-height:85vh; overflow-y:auto; }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>📋 Medical Reports</h2>
                <p>Your complete health history and prescriptions</p>
            </div>
        </div>
        <div class="page-content">
            <c:choose>
                <c:when test="${empty reports}">
                    <div class="card">
                        <div class="empty-state">
                            <div class="empty-icon">📋</div>
                            <h3>No medical reports yet</h3>
                            <p>Reports will appear here after your doctor completes a consultation and adds your diagnosis.</p>
                            <a href="${pageContext.request.contextPath}/patient/book" class="btn btn-primary">Book Appointment</a>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="report-grid">
                        <c:forEach var="report" items="${reports}">
                            <div class="report-card">
                                <div class="report-card-top">
                                    <div class="report-icon">📄</div>
                                    <div>
                                        <div style="font-weight:700; font-size:0.95rem;">${report.title}</div>
                                        <div style="font-size:0.8rem; color:var(--teal); font-weight:600;">Dr. ${report.doctorName}</div>
                                        <div style="font-size:0.75rem; color:#94a3b8;">${report.doctorSpecialization}</div>
                                    </div>
                                </div>
                                <div class="report-card-body">
                                    <div class="report-meta">📅 ${report.reportDate}</div>
                                    <div class="report-section">
                                        <h4>Diagnosis</h4>
                                        <p>${report.diagnosis != null && report.diagnosis.length() > 80 ? report.diagnosis.substring(0,80).concat('...') : report.diagnosis}</p>
                                    </div>
                                    <button class="btn btn-outline btn-sm" onclick="viewReport('${report.title}','${report.doctorName}','${report.reportDate}','${report.diagnosis}','${report.prescription}')">View Full Report</button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<!-- MODAL -->
<div class="modal-overlay" id="reportModal" onclick="if(event.target===this)closeModal()">
    <div class="modal">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
            <h3 id="modalTitle" style="font-size:1.1rem;"></h3>
            <button onclick="closeModal()" style="background:none;border:none;font-size:1.4rem;cursor:pointer;color:#94a3b8;">✕</button>
        </div>
        <div id="modalMeta" style="font-size:0.85rem; color:var(--muted); margin-bottom:20px;"></div>
        <div style="margin-bottom:16px;">
            <h4 style="font-size:0.75rem; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); margin-bottom:8px;">Diagnosis</h4>
            <p id="modalDiagnosis" style="font-size:0.9rem; line-height:1.6; padding:14px; background:#f8fafc; border-radius:8px;"></p>
        </div>
        <div>
            <h4 style="font-size:0.75rem; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); margin-bottom:8px;">Prescription</h4>
            <p id="modalPrescription" style="font-size:0.9rem; line-height:1.6; padding:14px; background:#f0fdf4; border-radius:8px; border-left:3px solid var(--teal);"></p>
        </div>
    </div>
</div>
<script>
function viewReport(title, doctor, date, diagnosis, prescription) {
    document.getElementById('modalTitle').textContent = title;
    document.getElementById('modalMeta').textContent = 'Dr. ' + doctor + ' · ' + date;
    document.getElementById('modalDiagnosis').textContent = diagnosis || 'Not specified';
    document.getElementById('modalPrescription').textContent = prescription || 'No prescription';
    document.getElementById('reportModal').classList.add('open');
}
function closeModal() { document.getElementById('reportModal').classList.remove('open'); }
</script>
</body>
</html>
