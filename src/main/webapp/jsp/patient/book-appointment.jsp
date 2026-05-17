<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Appointment — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .booking-layout { display: grid; grid-template-columns: 1fr 380px; gap: 24px; }
        .doctor-select-card { background: white; border: 2px solid var(--border); border-radius: 14px; padding: 20px; cursor: pointer; transition: all 0.2s; margin-bottom: 12px; display: flex; align-items: center; gap: 16px; }
        .doctor-select-card:hover { border-color: var(--teal-light); }
        .doctor-select-card.selected { border-color: var(--teal); background: var(--accent); }
        .doc-avatar-sm { width: 48px; height: 48px; border-radius: 50%; background: linear-gradient(135deg, var(--teal), #0891b2); display: flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: 1rem; flex-shrink: 0; }
        .slot-picker { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; }
        .time-slot { padding: 10px 8px; text-align: center; border: 1.5px solid var(--border); border-radius: 8px; font-size: 0.82rem; font-weight: 600; cursor: pointer; transition: all 0.2s; background: white; color: var(--navy); }
        .time-slot:hover { border-color: var(--teal); color: var(--teal); background: var(--accent); }
        .time-slot.active { border-color: var(--teal); background: var(--teal); color: white; }
        .summary-card { background: white; border: 1px solid var(--border); border-radius: 14px; padding: 24px; position: sticky; top: 80px; }
        .summary-row { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; border-bottom: 1px solid #f1f5f9; font-size: 0.88rem; }
        .summary-row:last-of-type { border-bottom: none; }
        .summary-row .label { color: var(--muted); }
        .summary-row .value { font-weight: 600; }
        @media (max-width: 900px) { .booking-layout { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>📅 Book Appointment</h2>
                <p>Find a doctor and schedule your visit</p>
            </div>
        </div>

        <div class="page-content">
            <c:if test="${not empty error}">
                <div class="alert alert-error">⚠️ ${error}</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/patient/book" method="post" id="bookingForm">
                <div class="booking-layout">
                    <!-- LEFT: Doctor Selection + Date/Time -->
                    <div>
                        <!-- Step 1: Select Doctor -->
                        <div class="card" style="margin-bottom:20px;">
                            <div class="card-header">
                                <h3 class="card-title">Step 1 — Choose a Doctor</h3>
                            </div>
                            <div class="card-body">
                                <c:choose>
                                    <c:when test="${empty doctors}">
                                        <div class="empty-state" style="padding:30px 0;">
                                            <p>No doctors available at the moment.</p>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="doc" items="${doctors}">
                                            <div class="doctor-select-card ${selectedDoctor != null && selectedDoctor.id == doc.id ? 'selected' : ''}"
                                                 onclick="selectDoctor(${doc.id}, '${doc.fullName}', '${doc.specializationName}', ${doc.consultationFee})">
                                                <div class="doc-avatar-sm">${doc.fullName.substring(0,1)}</div>
                                                <div style="flex:1;">
                                                    <div style="font-weight:700; font-size:0.95rem;">Dr. ${doc.fullName}</div>
                                                    <div style="font-size:0.8rem; color:var(--teal); font-weight:600;">${doc.specializationName}</div>
                                                    <div style="font-size:0.78rem; color:#64748b;">${doc.qualification} · ${doc.experienceYears} yrs exp</div>
                                                </div>
                                                <div style="text-align:right;">
                                                    <div style="font-family:'Sora',sans-serif; font-weight:800; color:var(--teal);">₹${doc.consultationFee}</div>
                                                    <div style="font-size:0.72rem; color:#94a3b8;">per visit</div>
                                                    <div style="font-size:0.8rem; color:#f59e0b;">⭐ ${doc.rating}</div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <!-- Step 2: Select Date -->
                        <div class="card" style="margin-bottom:20px;">
                            <div class="card-header">
                                <h3 class="card-title">Step 2 — Select Date</h3>
                            </div>
                            <div class="card-body">
                                <div class="form-group" style="margin-bottom:0;">
                                    <label for="appointmentDate">Appointment Date</label>
                                    <input type="date" id="appointmentDate" name="appointmentDate" required
                                           min="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>"
                                           onchange="generateTimeSlots()">
                                </div>
                            </div>
                        </div>

                        <!-- Step 3: Select Time -->
                        <div class="card" style="margin-bottom:20px;">
                            <div class="card-header">
                                <h3 class="card-title">Step 3 — Select Time Slot</h3>
                            </div>
                            <div class="card-body">
                                <input type="hidden" id="appointmentTime" name="appointmentTime" required>
                                <div id="timeSlotContainer">
                                    <p style="color:#94a3b8; font-size:0.88rem;">Please select a doctor and date first.</p>
                                </div>
                            </div>
                        </div>

                        <!-- Step 4: Reason -->
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title">Step 4 — Describe Your Concern</h3>
                            </div>
                            <div class="card-body">
                                <div class="form-group" style="margin-bottom:0;">
                                    <label for="reason">Reason for Visit</label>
                                    <textarea id="reason" name="reason" rows="3" placeholder="Briefly describe your symptoms or reason for the visit..." required></textarea>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- RIGHT: Summary -->
                    <div>
                        <div class="summary-card">
                            <h3 style="font-size:1rem; margin-bottom:20px;">Booking Summary</h3>
                            <div class="summary-row">
                                <span class="label">Doctor</span>
                                <span class="value" id="sumDoctor">—</span>
                            </div>
                            <div class="summary-row">
                                <span class="label">Specialization</span>
                                <span class="value" id="sumSpec">—</span>
                            </div>
                            <div class="summary-row">
                                <span class="label">Date</span>
                                <span class="value" id="sumDate">—</span>
                            </div>
                            <div class="summary-row">
                                <span class="label">Time</span>
                                <span class="value" id="sumTime">—</span>
                            </div>
                            <div style="margin: 16px 0; padding: 16px; background: var(--accent); border-radius: 10px; display: flex; justify-content: space-between; align-items: center;">
                                <span style="font-weight:600; color:var(--slate);">Consultation Fee</span>
                                <span style="font-family:'Sora',sans-serif; font-size:1.3rem; font-weight:800; color:var(--teal);" id="sumFee">₹0</span>
                            </div>
                            <input type="hidden" id="doctorId" name="doctorId">
                            <button type="submit" class="btn btn-primary" style="width:100%; justify-content:center; padding:13px;">Confirm Appointment →</button>
                            <p style="text-align:center; font-size:0.75rem; color:#94a3b8; margin-top:12px;">You can cancel anytime before your visit</p>
                        </div>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    let selectedDoctorId = null;

    function selectDoctor(id, name, spec, fee) {
        selectedDoctorId = id;
        document.getElementById('doctorId').value = id;
        document.getElementById('sumDoctor').textContent = 'Dr. ' + name;
        document.getElementById('sumSpec').textContent = spec;
        document.getElementById('sumFee').textContent = '₹' + fee;

        document.querySelectorAll('.doctor-select-card').forEach(c => c.classList.remove('selected'));
        event.currentTarget.classList.add('selected');

        generateTimeSlots();
    }

    function generateTimeSlots() {
        const dateInput = document.getElementById('appointmentDate');
        if (!selectedDoctorId || !dateInput.value) return;

        const date = new Date(dateInput.value);
        const days = ['SUNDAY','MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY'];
        const dayName = days[date.getDay()];
        document.getElementById('sumDate').textContent = dateInput.value;

        // Generate slots from 9am to 5pm with 30 min intervals
        const container = document.getElementById('timeSlotContainer');
        container.innerHTML = '<div class="slot-picker" id="slotPicker"></div>';
        const picker = document.getElementById('slotPicker');

        const slots = [];
        for (let h = 9; h < 17; h++) {
            const hourStr = h < 10 ? '0' + h : '' + h;
            slots.push(hourStr + ':00');
            slots.push(hourStr + ':30');
        }

        slots.forEach(slot => {
            const btn = document.createElement('div');
            btn.className = 'time-slot';
            btn.textContent = slot;
            btn.onclick = () => {
                document.querySelectorAll('.time-slot').forEach(s => s.classList.remove('active'));
                btn.classList.add('active');
                document.getElementById('appointmentTime').value = slot;
                document.getElementById('sumTime').textContent = slot;
            };
            picker.appendChild(btn);
        });
    }

    // Pre-select if doctor was provided
    <c:if test="${selectedDoctor != null}">
    selectDoctor(${selectedDoctor.id}, '${selectedDoctor.fullName}', '${selectedDoctor.specializationName}', ${selectedDoctor.consultationFee});
    </c:if>
</script>
</body>
</html>
