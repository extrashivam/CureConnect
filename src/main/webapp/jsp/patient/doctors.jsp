<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Find Doctors — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .search-bar { position:relative; margin-bottom:24px; }
        .search-bar input { padding-left:42px; font-size:0.95rem; }
        .search-bar::before { content:'🔍'; position:absolute; left:14px; top:50%; transform:translateY(-50%); font-size:0.9rem; z-index:1; }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>👨‍⚕️ Find Doctors</h2>
                <p>Browse our network of expert specialists</p>
            </div>
        </div>
        <div class="page-content">
            <div class="search-bar">
                <input type="text" id="searchInput" placeholder="Search by name or specialization..." oninput="filterDoctors()">
            </div>

            <div class="doctor-grid" id="doctorGrid">
                <c:forEach var="doc" items="${doctors}">
                    <div class="doctor-card" data-name="${doc.fullName}" data-spec="${doc.specializationName}">
                        <div class="doc-avatar">${doc.fullName.substring(0,1)}</div>
                        <div class="doc-name">Dr. ${doc.fullName}</div>
                        <div class="doc-spec">${doc.specializationName}</div>
                        <div class="doc-qual">${doc.qualification}</div>
                        <div class="doc-meta">
                            <div class="doc-meta-item"><strong>${doc.experienceYears}</strong> yrs exp</div>
                            <div class="doc-meta-item">⭐ <strong>${doc.rating}</strong></div>
                            <div class="doc-meta-item"><strong>${doc.totalReviews}</strong> reviews</div>
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; padding-top:12px; border-top:1px solid #f1f5f9;">
                            <div class="doc-fee">₹${doc.consultationFee}</div>
                            <a href="${pageContext.request.contextPath}/patient/book?doctorId=${doc.id}" class="btn btn-primary btn-sm">Book Now</a>
                        </div>
                        <c:if test="${not empty doc.bio}">
                            <p style="font-size:0.8rem; color:#64748b; margin-top:12px; line-height:1.5;">${doc.bio}</p>
                        </c:if>
                    </div>
                </c:forEach>
            </div>

            <c:if test="${empty doctors}">
                <div class="card"><div class="empty-state">
                    <div class="empty-icon">👨‍⚕️</div>
                    <h3>No doctors found</h3>
                    <p>No doctors are currently registered in the system.</p>
                </div></div>
            </c:if>
        </div>
    </div>
</div>
<script>
function filterDoctors() {
    const q = document.getElementById('searchInput').value.toLowerCase();
    document.querySelectorAll('.doctor-card').forEach(card => {
        const name = card.dataset.name.toLowerCase();
        const spec = card.dataset.spec.toLowerCase();
        card.style.display = (name.includes(q) || spec.includes(q)) ? '' : 'none';
    });
}
</script>
</body>
</html>
