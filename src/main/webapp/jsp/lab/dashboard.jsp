<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lab Dashboard — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        :root { --teal:#0d9488; --teal-dark:#0f766e; --navy:#0f172a; --muted:#64748b; --border:#e2e8f0; --bg:#f8fafc; --accent:#f0fdfa; --danger:#ef4444; --warning:#f59e0b; --success:#10b981; }
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--navy); display:flex; min-height:100vh; }
        
        .main-content { flex:1; padding:40px; margin-left:260px; overflow-y:auto; }
        
        .page-header { margin-bottom:30px; display:flex; justify-content:space-between; align-items:flex-end; }
        .page-title { font-family:'Sora',sans-serif; font-size:2rem; font-weight:700; color:var(--navy); margin-bottom:8px; }
        .page-subtitle { color:var(--muted); font-size:0.95rem; }
        
        .dashboard-grid { display:grid; grid-template-columns:1fr; gap:24px; margin-bottom:30px; }
        
        .card { background:white; border-radius:16px; border:1px solid var(--border); overflow:hidden; box-shadow:0 4px 20px rgba(0,0,0,0.03); }
        .card-header { padding:20px 24px; border-bottom:1px solid var(--border); background:#fff; display:flex; justify-content:space-between; align-items:center; }
        .card-title { font-family:'Sora',sans-serif; font-weight:700; font-size:1.1rem; }
        .card-body { padding:24px; }
        
        table { width:100%; border-collapse:collapse; }
        th { text-align:left; padding:12px 16px; font-size:0.8rem; font-weight:600; color:var(--muted); text-transform:uppercase; letter-spacing:0.5px; border-bottom:2px solid var(--border); }
        td { padding:16px; border-bottom:1px solid var(--border); vertical-align:middle; font-size:0.95rem; }
        tr:last-child td { border-bottom:none; }
        
        .badge { padding:6px 12px; border-radius:20px; font-size:0.8rem; font-weight:600; display:inline-block; }
        .badge-pending { background:#fef3c7; color:#b45309; }
        .badge-completed { background:#d1fae5; color:#047857; }
        
        .btn { padding:8px 16px; border-radius:8px; font-size:0.9rem; font-weight:600; cursor:pointer; text-decoration:none; display:inline-block; border:none; transition:all 0.2s; }
        .btn-sm { padding:6px 12px; font-size:0.85rem; }
        .btn-teal { background:var(--teal); color:white; }
        .btn-teal:hover { background:var(--teal-dark); }
        
        .alert { padding:16px; border-radius:12px; margin-bottom:24px; font-weight:500; font-size:0.95rem; }
        .alert-success { background:#d1fae5; color:#047857; border:1px solid #a7f3d0; }
        .alert-error { background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; }

        .result-input { padding:8px; border:1px solid var(--border); border-radius:6px; width:100%; font-family:monospace; margin-bottom:8px; }
    </style>
</head>
<body>
    <jsp:include page="/jsp/sidebar.jsp" />
    
    <div class="main-content">
        <div class="page-header">
            <div>
                <h1 class="page-title">Laboratory Dashboard</h1>
                <p class="page-subtitle">Manage lab test orders and upload results.</p>
            </div>
        </div>

        <c:if test="${param.success == 'updated'}">
            <div class="alert alert-success">✅ Lab results successfully uploaded.</div>
        </c:if>
        
        <c:if test="${not empty error}">
            <div class="alert alert-error">⚠️ ${error}</div>
        </c:if>

        <div class="dashboard-grid">
            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">Pending & Completed Lab Tests</h2>
                </div>
                <div class="card-body" style="padding:0;">
                    <c:choose>
                        <c:when test="${empty tests}">
                            <div style="padding:40px; text-align:center; color:var(--muted);">
                                No lab tests found.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <table>
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Patient</th>
                                        <th>Doctor</th>
                                        <th>Test Name</th>
                                        <th>Status</th>
                                        <th>Result / Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="test" items="${tests}">
                                        <tr>
                                            <td><fmt:formatDate value="${test.createdAt}" pattern="MMM dd, yyyy" /></td>
                                            <td><strong>${test.patientName}</strong></td>
                                            <td>${test.doctorName}</td>
                                            <td>${test.testName}</td>
                                            <td>
                                                <span class="badge ${test.status == 'PENDING' ? 'badge-pending' : 'badge-completed'}">
                                                    ${test.status}
                                                </span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${test.status == 'PENDING'}">
                                                        <form action="${pageContext.request.contextPath}/lab/updateResult" method="post" style="display:inline;">
                                                            <input type="hidden" name="testId" value="${test.id}">
                                                            <textarea name="result" class="result-input" rows="2" placeholder="Enter test results..." required></textarea>
                                                            <button type="submit" class="btn btn-sm btn-teal">Upload Result</button>
                                                        </form>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div style="font-family:monospace; font-size:0.85rem; background:#f1f5f9; padding:8px; border-radius:6px; white-space:pre-wrap;">${test.result}</div>
                                                    </c:otherwise>
                                                </c:choose>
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
