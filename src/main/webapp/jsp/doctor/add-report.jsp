<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Medical Report — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>📝 Add Medical Report</h2>
                <p>Create a diagnosis and prescription for your patient</p>
            </div>
        </div>
        <div class="page-content">
            <c:if test="${not empty error}">
                <div class="alert alert-error">⚠️ ${error}</div>
            </c:if>

            <div style="max-width:720px; margin:0 auto;">
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Patient Medical Report</h3>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/doctor/add-report" method="post">

                            <!-- Link to appointment -->
                            <div class="form-group">
                                <label for="appointmentId">Linked Appointment (Optional)</label>
                                <select name="appointmentId" id="appointmentId" onchange="fillPatientId(this)">
                                    <option value="">-- Select an appointment --</option>
                                    <c:forEach var="appt" items="${appointments}">
                                        <c:if test="${appt.status == 'CONFIRMED' || appt.status == 'COMPLETED'}">
                                            <option value="${appt.id}" data-patient="${appt.patientId}"
                                                ${appointment != null && appointment.id == appt.id ? 'selected' : ''}>
                                                #${appt.id} — ${appt.patientName} — ${appt.appointmentDate} ${appt.appointmentTime}
                                            </option>
                                        </c:if>
                                    </c:forEach>
                                </select>
                                <div class="form-hint">Selecting an appointment will auto-complete the patient and mark it as completed.</div>
                            </div>

                            <div class="form-group">
                                <label for="patientId">Patient ID *</label>
                                <input type="number" name="patientId" id="patientId" required
                                       value="${appointment != null ? appointment.patientId : ''}"
                                       placeholder="Enter patient user ID">
                                <div class="form-hint">Auto-filled when you select an appointment above.</div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label for="title">Report Title *</label>
                                    <input type="text" name="title" id="title" required placeholder="e.g. Annual Checkup Report, ECG Report">
                                </div>
                                <div class="form-group">
                                    <label for="reportDate">Report Date *</label>
                                    <input type="date" name="reportDate" id="reportDate" required
                                           value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                                </div>
                            </div>
                            
                            <!-- Vitals -->
                            <div class="card-title" style="font-size:1rem; margin-top:10px; margin-bottom:15px; border-bottom:1px solid #eee; padding-bottom:5px;">Patient Vitals</div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="bloodPressure">Blood Pressure</label>
                                    <input type="text" name="bloodPressure" id="bloodPressure" placeholder="120/80">
                                </div>
                                <div class="form-group">
                                    <label for="temperature">Temperature (°F)</label>
                                    <input type="number" step="0.1" name="temperature" id="temperature" placeholder="98.6">
                                </div>
                                <div class="form-group">
                                    <label for="weight">Weight (kg)</label>
                                    <input type="number" step="0.1" name="weight" id="weight" placeholder="70.5">
                                </div>
                            </div>

                            <div class="card-title" style="font-size:1rem; margin-top:10px; margin-bottom:15px; border-bottom:1px solid #eee; padding-bottom:5px;">Clinical Details</div>

                            <div class="form-group">
                                <label for="diagnosis">Diagnosis *</label>
                                <textarea name="diagnosis" id="diagnosis" rows="4" required
                                          placeholder="Describe the patient's condition, findings from examination and tests..."></textarea>
                            </div>

                            <div class="form-group">
                                <label for="prescription">Prescription / Treatment Plan *</label>
                                <textarea name="prescription" id="prescription" rows="5" required
                                          placeholder="List medications, dosages, duration. E.g.&#10;1. Tab. Amlodipine 5mg - Once daily for 30 days&#10;2. Tab. Atorvastatin 10mg - Once at night&#10;Follow-up after 2 weeks."></textarea>
                                <div class="form-hint" style="color:var(--teal); font-weight:600; margin-top:5px;">Note: Any prescription entered here will automatically be sent to the Pharmacy.</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="labTests">Lab Tests to Order (Optional)</label>
                                <input type="text" name="labTests" id="labTests" placeholder="e.g. Complete Blood Count, Lipid Profile">
                                <div class="form-hint">Separate multiple tests with commas. These will be sent directly to the Laboratory.</div>
                            </div>

                            <div style="display:flex; gap:12px; justify-content:flex-end;">
                                <a href="${pageContext.request.contextPath}/doctor/reports" class="btn btn-secondary">Cancel</a>
                                <button type="submit" class="btn btn-primary">Save Report →</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
function fillPatientId(select) {
    const opt = select.options[select.selectedIndex];
    const pid = opt.dataset.patient;
    if (pid) document.getElementById('patientId').value = pid;
}
// Pre-fill if appointment passed
<c:if test="${appointment != null}">
document.getElementById('patientId').value = '${appointment.patientId}';
</c:if>
</script>
</body>
</html>
