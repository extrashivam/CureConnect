<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Availability — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .avail-day-card { background:white; border:1.5px solid var(--border); border-radius:12px; padding:20px; margin-bottom:14px; transition:all 0.2s; }
        .avail-day-card.enabled { border-color:var(--teal-light); background:var(--accent); }
        .avail-day-header { display:flex; align-items:center; gap:14px; margin-bottom:14px; }
        .day-name { font-family:'Sora',sans-serif; font-weight:700; font-size:1rem; width:110px; }
        .toggle-switch { position:relative; display:inline-block; width:44px; height:24px; }
        .toggle-switch input { display:none; }
        .toggle-slider { position:absolute; inset:0; background:#cbd5e1; border-radius:24px; cursor:pointer; transition:0.3s; }
        .toggle-slider::before { content:''; position:absolute; width:18px; height:18px; left:3px; top:3px; background:white; border-radius:50%; transition:0.3s; }
        input:checked + .toggle-slider { background:var(--teal); }
        input:checked + .toggle-slider::before { transform:translateX(20px); }
        .time-inputs { display:flex; gap:14px; align-items:center; }
        .time-inputs label { font-size:0.8rem; font-weight:600; color:var(--muted); }
        .time-inputs input { width:130px; }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>🕒 Manage Availability</h2>
                <p>Set your weekly schedule for patient bookings</p>
            </div>
        </div>
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <div style="max-width:700px; margin:0 auto;">
                <div class="alert alert-info">ℹ️ Enable days you're available and set your working hours. Patients will only be able to book slots on your available days.</div>

                <form action="${pageContext.request.contextPath}/doctor/availability" method="post">
                    <%
                        String[] days = {"MONDAY","TUESDAY","WEDNESDAY","THURSDAY","FRIDAY","SATURDAY","SUNDAY"};
                        String[] dayLabels = {"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"};
                        java.util.Map<String,String[]> availMap = new java.util.HashMap<>();
                        java.util.List<String[]> availability = (java.util.List<String[]>) request.getAttribute("availability");
                        if (availability != null) {
                            for (String[] row : availability) availMap.put(row[0], row);
                        }
                    %>
                    <% for (int i = 0; i < days.length; i++) {
                        String day = days[i];
                        String label = dayLabels[i];
                        String[] avail = availMap.get(day);
                        boolean enabled = avail != null;
                        String start = enabled ? avail[1].substring(0,5) : "09:00";
                        String end   = enabled ? avail[2].substring(0,5) : "17:00";
                    %>
                    <div class="avail-day-card <%= enabled ? "enabled" : "" %>" id="dayCard_<%= day %>">
                        <div class="avail-day-header">
                            <span class="day-name"><%= label %></span>
                            <label class="toggle-switch">
                                <input type="checkbox" name="enabled_<%= day %>" id="toggle_<%= day %>" <%= enabled ? "checked" : "" %>
                                       onchange="toggleDay('<%= day %>', this.checked)">
                                <span class="toggle-slider"></span>
                            </label>
                            <span style="font-size:0.82rem; color:var(--muted);" id="status_<%= day %>"><%= enabled ? "Available" : "Not Available" %></span>
                        </div>
                        <div class="time-inputs" id="times_<%= day %>" style="<%= enabled ? "" : "opacity:0.4; pointer-events:none;" %>">
                            <label>From</label>
                            <input type="time" name="start_<%= day %>" value="<%= start %>" required>
                            <label>To</label>
                            <input type="time" name="end_<%= day %>" value="<%= end %>" required>
                        </div>
                    </div>
                    <% } %>

                    <div style="text-align:right; margin-top:20px;">
                        <button type="submit" class="btn btn-primary" style="padding:12px 32px;">Save Schedule →</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
<script>
function toggleDay(day, enabled) {
    const card = document.getElementById('dayCard_' + day);
    const times = document.getElementById('times_' + day);
    const status = document.getElementById('status_' + day);
    card.classList.toggle('enabled', enabled);
    times.style.opacity = enabled ? '1' : '0.4';
    times.style.pointerEvents = enabled ? 'auto' : 'none';
    status.textContent = enabled ? 'Available' : 'Not Available';
}
</script>
</body>
</html>
