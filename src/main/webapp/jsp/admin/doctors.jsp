<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Doctors — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><h2>👨‍⚕️ Manage Doctors</h2><p>View and manage all registered doctors</p></div>
            <a href="${pageContext.request.contextPath}/admin/add-doctor" class="btn btn-primary">+ Add Doctor</a>
        </div>
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>
            <div class="doctor-grid">
                <c:forEach var="doc" items="${doctors}">
                    <div class="doctor-card">
                        <div class="doc-avatar">${doc.fullName.substring(0,1)}</div>
                        <div class="doc-name">Dr. ${doc.fullName}</div>
                        <div class="doc-spec">${doc.specializationName}</div>
                        <div class="doc-qual">${doc.qualification}</div>
                        <div class="doc-meta">
                            <div class="doc-meta-item"><strong>${doc.experienceYears}</strong> yrs</div>
                            <div class="doc-meta-item">⭐ <strong>${doc.rating}</strong></div>
                        </div>
                        <div style="display:flex;justify-content:space-between;align-items:center;padding-top:12px;border-top:1px solid #f1f5f9;">
                            <div class="doc-fee">₹${doc.consultationFee}</div>
                            <div style="font-size:0.78rem; color:#64748b;">${doc.email}</div>
                        </div>
                    </div>
                </c:forEach>
            </div>
            <c:if test="${empty doctors}">
                <div class="card"><div class="empty-state">
                    <div class="empty-icon">👨‍⚕️</div><h3>No doctors registered</h3>
                    <a href="${pageContext.request.contextPath}/admin/add-doctor" class="btn btn-primary">Add First Doctor</a>
                </div></div>
            </c:if>
        </div>
    </div>
</div>
</body>
</html>
