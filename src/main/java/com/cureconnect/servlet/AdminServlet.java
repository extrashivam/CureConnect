package com.cureconnect.servlet;

import com.cureconnect.dao.*;
import com.cureconnect.model.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(urlPatterns = {"/admin/dashboard", "/admin/appointments", "/admin/doctors",
        "/admin/patients", "/admin/reports", "/admin/add-doctor", "/admin/update-appointment",
        "/admin/billing", "/admin/generate-bill", "/admin/mark-paid"})
public class AdminServlet extends HttpServlet {

    private AppointmentDAO appointmentDAO = new AppointmentDAO();
    private DoctorDAO doctorDAO = new DoctorDAO();
    private UserDAO userDAO = new UserDAO();
    private MedicalReportDAO reportDAO = new MedicalReportDAO();
    private BillDAO billDAO = new BillDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req, resp)) return;
        String path = req.getServletPath();

        try {
            switch (path) {
                case "/admin/dashboard":
                    loadDashboard(req);
                    req.getRequestDispatcher("/jsp/admin/dashboard.jsp").forward(req, resp);
                    break;
                case "/admin/appointments":
                    List<Appointment> appointments = appointmentDAO.getAllAppointments();
                    req.setAttribute("appointments", appointments);
                    req.getRequestDispatcher("/jsp/admin/appointments.jsp").forward(req, resp);
                    break;
                case "/admin/doctors":
                    List<Doctor> doctors = doctorDAO.getAllDoctors();
                    req.setAttribute("doctors", doctors);
                    req.getRequestDispatcher("/jsp/admin/doctors.jsp").forward(req, resp);
                    break;
                case "/admin/patients":
                    List<User> patients = userDAO.getAllPatients();
                    req.setAttribute("patients", patients);
                    req.getRequestDispatcher("/jsp/admin/patients.jsp").forward(req, resp);
                    break;
                case "/admin/reports":
                    List<MedicalReport> reports = reportDAO.getAllReports();
                    req.setAttribute("reports", reports);
                    req.getRequestDispatcher("/jsp/admin/reports.jsp").forward(req, resp);
                    break;
                case "/admin/add-doctor":
                    req.getRequestDispatcher("/jsp/admin/add-doctor.jsp").forward(req, resp);
                    break;
                case "/admin/billing":
                    List<Bill> bills = billDAO.getAllBills();
                    req.setAttribute("bills", bills);
                    
                    // For the generate bill form
                    List<Appointment> completedAppts = appointmentDAO.getAllAppointments();
                    completedAppts.removeIf(a -> !"COMPLETED".equals(a.getStatus()));
                    req.setAttribute("completedAppointments", completedAppts);
                    
                    req.getRequestDispatcher("/jsp/admin/billing.jsp").forward(req, resp);
                    break;
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Error: " + e.getMessage());
            req.getRequestDispatcher("/jsp/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req, resp)) return;
        String path = req.getServletPath();

        try {
            if ("/admin/add-doctor".equals(path)) {
                handleAddDoctor(req, resp);
            } else if ("/admin/update-appointment".equals(path)) {
                int apptId = Integer.parseInt(req.getParameter("appointmentId"));
                String status = req.getParameter("status");
                appointmentDAO.updateStatus(apptId, status);
                req.getSession().setAttribute("successMessage", "Appointment updated.");
                resp.sendRedirect(req.getContextPath() + "/admin/appointments");
            } else if ("/admin/generate-bill".equals(path)) {
                handleGenerateBill(req, resp);
            } else if ("/admin/mark-paid".equals(path)) {
                int billId = Integer.parseInt(req.getParameter("billId"));
                billDAO.markAsPaid(billId);
                req.getSession().setAttribute("successMessage", "Bill marked as PAID.");
                resp.sendRedirect(req.getContextPath() + "/admin/billing");
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Error: " + e.getMessage());
            req.getRequestDispatcher("/jsp/error.jsp").forward(req, resp);
        }
    }

    private void loadDashboard(HttpServletRequest req) throws SQLException {
        req.setAttribute("totalDoctors", doctorDAO.getTotalDoctors());
        req.setAttribute("totalPatients", userDAO.getAllPatients().size());
        req.setAttribute("totalAppointments", appointmentDAO.getTotalAppointments());
        req.setAttribute("totalReports", reportDAO.getTotalReports());
        req.setAttribute("pendingCount", appointmentDAO.getAppointmentCountByStatus("PENDING"));
        req.setAttribute("confirmedCount", appointmentDAO.getAppointmentCountByStatus("CONFIRMED"));
        req.setAttribute("completedCount", appointmentDAO.getAppointmentCountByStatus("COMPLETED"));
        req.setAttribute("cancelledCount", appointmentDAO.getAppointmentCountByStatus("CANCELLED"));
        List<Appointment> recentAppts = appointmentDAO.getAllAppointments();
        req.setAttribute("recentAppointments", recentAppts.subList(0, Math.min(10, recentAppts.size())));
    }

    private void handleAddDoctor(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException, ServletException {
        // Create user first
        User user = new User();
        user.setFullName(req.getParameter("fullName"));
        user.setEmail(req.getParameter("email"));
        user.setPassword(req.getParameter("password"));
        user.setPhone(req.getParameter("phone"));
        user.setRole("DOCTOR");

        if (userDAO.emailExists(user.getEmail())) {
            req.setAttribute("error", "Email already exists.");
            req.getRequestDispatcher("/jsp/admin/add-doctor.jsp").forward(req, resp);
            return;
        }

        User savedUser = userDAO.register(user);

        // Create doctor profile
        Doctor doctor = new Doctor();
        doctor.setUserId(savedUser.getId());
        doctor.setSpecializationId(Integer.parseInt(req.getParameter("specializationId")));
        doctor.setQualification(req.getParameter("qualification"));
        doctor.setExperienceYears(Integer.parseInt(req.getParameter("experienceYears")));
        doctor.setConsultationFee(Double.parseDouble(req.getParameter("consultationFee")));
        doctor.setBio(req.getParameter("bio"));

        doctorDAO.addDoctor(doctor);
        req.getSession().setAttribute("successMessage", "Doctor added successfully.");
        resp.sendRedirect(req.getContextPath() + "/admin/doctors");
    }

    private void handleGenerateBill(HttpServletRequest req, HttpServletResponse resp) throws SQLException, IOException {
        Bill bill = new Bill();
        int apptId = Integer.parseInt(req.getParameter("appointmentId"));
        Appointment appt = appointmentDAO.getAppointmentById(apptId);
        
        bill.setAppointmentId(apptId);
        bill.setPatientId(appt.getPatientId());
        
        double subtotal = Double.parseDouble(req.getParameter("subtotal"));
        double tax = Double.parseDouble(req.getParameter("tax"));
        double discount = Double.parseDouble(req.getParameter("discount"));
        double netAmount = subtotal + tax - discount;
        
        bill.setSubtotal(subtotal);
        bill.setTax(tax);
        bill.setDiscount(discount);
        bill.setNetAmount(netAmount);
        bill.setPaymentStatus("PENDING");
        
        if (billDAO.createBill(bill)) {
            req.getSession().setAttribute("successMessage", "Bill generated successfully.");
        } else {
            req.getSession().setAttribute("error", "Failed to generate bill.");
        }
        resp.sendRedirect(req.getContextPath() + "/admin/billing");
    }

    private boolean isAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return false;
        }
        User user = (User) session.getAttribute("user");
        if (!"ADMIN".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return false;
        }
        return true;
    }
}
