<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Billing & Invoices — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="app-layout">
    <jsp:include page="/jsp/sidebar.jsp"/>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title">
                <h2>💳 Billing & Invoices</h2>
                <p>Generate bills and track payments</p>
            </div>
        </div>
        
        <div class="page-content">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success">✅ ${sessionScope.successMessage}</div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div class="alert alert-error">⚠️ ${sessionScope.error}</div>
                <c:remove var="error" scope="session"/>
            </c:if>

            <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 24px;">
                <!-- Generate Bill Form -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Generate New Bill</h3>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/generate-bill" method="post">
                            <div class="form-group">
                                <label for="appointmentId">Select Appointment</label>
                                <select name="appointmentId" id="appointmentId" required>
                                    <option value="">-- Choose Completed Appointment --</option>
                                    <c:forEach var="appt" items="${completedAppointments}">
                                        <option value="${appt.id}">#${appt.id} - ${appt.patientName} (${appt.appointmentDate})</option>
                                    </c:forEach>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="subtotal">Consultation / Services Fee (₹)</label>
                                <input type="number" step="0.01" name="subtotal" id="subtotal" required>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="tax">Tax (₹)</label>
                                    <input type="number" step="0.01" name="tax" id="tax" value="0.00" required>
                                </div>
                                <div class="form-group">
                                    <label for="discount">Discount (₹)</label>
                                    <input type="number" step="0.01" name="discount" id="discount" value="0.00" required>
                                </div>
                            </div>
                            
                            <button type="submit" class="btn btn-primary" style="width: 100%;">Generate Bill</button>
                        </form>
                    </div>
                </div>

                <!-- Bills List -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">Recent Invoices</h3>
                    </div>
                    <div class="card-body" style="padding: 0;">
                        <c:choose>
                            <c:when test="${empty bills}">
                                <div class="empty-state" style="padding: 40px; text-align: center;">
                                    <div style="font-size: 2rem; margin-bottom: 10px;">🧾</div>
                                    <h3 style="color: var(--navy); margin-bottom: 5px;">No invoices generated yet</h3>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <table style="width: 100%; border-collapse: collapse;">
                                    <thead>
                                        <tr>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Bill ID</th>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Patient</th>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Date</th>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Amount</th>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Status</th>
                                            <th style="text-align: left; padding: 12px 16px; border-bottom: 1px solid var(--border);">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="bill" items="${bills}">
                                            <tr>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);">#${bill.id}</td>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);"><strong>${bill.patientName}</strong></td>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);"><fmt:formatDate value="${bill.createdAt}" pattern="MMM dd, yyyy" /></td>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);">₹${bill.netAmount}</td>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);">
                                                    <span class="badge ${bill.paymentStatus == 'PAID' ? 'badge-confirmed' : 'badge-pending'}">
                                                        ${bill.paymentStatus}
                                                    </span>
                                                </td>
                                                <td style="padding: 12px 16px; border-bottom: 1px solid var(--border);">
                                                    <c:if test="${bill.paymentStatus == 'PENDING'}">
                                                        <form action="${pageContext.request.contextPath}/admin/mark-paid" method="post" style="display:inline;">
                                                            <input type="hidden" name="billId" value="${bill.id}">
                                                            <button type="submit" class="btn btn-sm btn-primary" style="padding: 4px 8px; font-size: 0.8rem;">Mark Paid</button>
                                                        </form>
                                                    </c:if>
                                                    <button type="button" class="btn btn-sm btn-secondary" style="padding: 4px 8px; font-size: 0.8rem;" onclick="window.print()">Print</button>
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
    </div>
</div>
</body>
</html>
