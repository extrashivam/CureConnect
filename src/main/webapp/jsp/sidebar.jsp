<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String role = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");
    String currentPath = request.getServletPath();
    String ctx = request.getContextPath();
%>
<aside class="sidebar">
    <div class="sidebar-logo">
        <div class="logo-mark">🏥</div>
        <span class="logo-text">Cure<span>Connect</span></span>
    </div>

    <nav class="sidebar-nav">
        <% if ("PATIENT".equals(role)) { %>
        <div class="nav-section-title">Main</div>
        <a href="<%= ctx %>/patient/dashboard" class="nav-item <%= currentPath.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a href="<%= ctx %>/patient/appointments" class="nav-item <%= currentPath.contains("appointments") ? "active" : "" %>">
            <span class="nav-icon">📅</span> My Appointments
        </a>
        <a href="<%= ctx %>/patient/book" class="nav-item <%= currentPath.contains("book") ? "active" : "" %>">
            <span class="nav-icon">➕</span> Book Appointment
        </a>
        <div class="nav-section-title">Health</div>
        <a href="<%= ctx %>/patient/reports" class="nav-item <%= currentPath.contains("reports") ? "active" : "" %>">
            <span class="nav-icon">📋</span> Medical Reports
        </a>
        <a href="<%= ctx %>/patient/doctors" class="nav-item <%= currentPath.contains("doctors") ? "active" : "" %>">
            <span class="nav-icon">👨‍⚕️</span> Find Doctors
        </a>

        <% } else if ("DOCTOR".equals(role)) { %>
        <div class="nav-section-title">Main</div>
        <a href="<%= ctx %>/doctor/dashboard" class="nav-item <%= currentPath.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a href="<%= ctx %>/doctor/appointments" class="nav-item <%= currentPath.contains("appointments") ? "active" : "" %>">
            <span class="nav-icon">📅</span> Appointments
        </a>
        <div class="nav-section-title">Medical</div>
        <a href="<%= ctx %>/doctor/reports" class="nav-item <%= currentPath.contains("reports") && !currentPath.contains("add") ? "active" : "" %>">
            <span class="nav-icon">📋</span> Medical Reports
        </a>
        <a href="<%= ctx %>/doctor/add-report" class="nav-item <%= currentPath.contains("add-report") ? "active" : "" %>">
            <span class="nav-icon">📝</span> Add Report
        </a>
        <div class="nav-section-title">Settings</div>
        <a href="<%= ctx %>/doctor/availability" class="nav-item <%= currentPath.contains("availability") ? "active" : "" %>">
            <span class="nav-icon">🕒</span> My Availability
        </a>

        <% } else if ("ADMIN".equals(role)) { %>
        <div class="nav-section-title">Overview</div>
        <a href="<%= ctx %>/admin/dashboard" class="nav-item <%= currentPath.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <div class="nav-section-title">Management</div>
        <a href="<%= ctx %>/admin/appointments" class="nav-item <%= currentPath.contains("appointments") ? "active" : "" %>">
            <span class="nav-icon">📅</span> Appointments
        </a>
        <a href="<%= ctx %>/admin/doctors" class="nav-item <%= currentPath.contains("doctors") && !currentPath.contains("add") ? "active" : "" %>">
            <span class="nav-icon">👨‍⚕️</span> Doctors
        </a>
        <a href="<%= ctx %>/admin/patients" class="nav-item <%= currentPath.contains("patients") ? "active" : "" %>">
            <span class="nav-icon">👥</span> Patients
        </a>
        <a href="<%= ctx %>/admin/reports" class="nav-item <%= currentPath.contains("reports") ? "active" : "" %>">
            <span class="nav-icon">📋</span> Medical Reports
        </a>
        <div class="nav-section-title">Actions</div>
        <a href="<%= ctx %>/admin/add-doctor" class="nav-item <%= currentPath.contains("add-doctor") ? "active" : "" %>">
            <span class="nav-icon">➕</span> Add Doctor
        </a>
        <a href="<%= ctx %>/admin/billing" class="nav-item <%= currentPath.contains("billing") ? "active" : "" %>">
            <span class="nav-icon">💳</span> Billing & Invoices
        </a>
        
        <% } else if ("PHARMACIST".equals(role)) { %>
        <div class="nav-section-title">Pharmacy</div>
        <a href="<%= ctx %>/pharmacist/dashboard" class="nav-item <%= currentPath.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">💊</span> Pharmacy Dashboard
        </a>
        
        <% } else if ("LAB_TECHNICIAN".equals(role)) { %>
        <div class="nav-section-title">Laboratory</div>
        <a href="<%= ctx %>/lab/dashboard" class="nav-item <%= currentPath.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">🔬</span> Lab Dashboard
        </a>
        <% } %>
    </nav>

    <div class="sidebar-footer">
        <div class="user-card">
            <div class="user-avatar"><%= userName != null ? userName.substring(0,1).toUpperCase() : "U" %></div>
            <div class="user-info">
                <div class="user-name"><%= userName != null ? userName : "User" %></div>
                <div class="user-role"><%= role != null ? role : "" %></div>
            </div>
        </div>
        <a href="<%= ctx %>/logout" class="logout-btn">🚪 Sign Out</a>
    </div>
</aside>
