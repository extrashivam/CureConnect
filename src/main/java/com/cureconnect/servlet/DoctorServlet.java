package com.cureconnect.servlet;

import com.cureconnect.dao.AppointmentDAO;
import com.cureconnect.dao.DoctorDAO;
import com.cureconnect.dao.MedicalReportDAO;
import com.cureconnect.dao.PharmacyOrderDAO;
import com.cureconnect.dao.LabTestDAO;
import com.cureconnect.model.Appointment;
import com.cureconnect.model.Doctor;
import com.cureconnect.model.MedicalReport;
import com.cureconnect.model.PharmacyOrder;
import com.cureconnect.model.LabTest;
import com.cureconnect.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.util.List;

@WebServlet(urlPatterns = {"/doctor/dashboard", "/doctor/appointments", "/doctor/reports",
        "/doctor/add-report", "/doctor/availability", "/doctor/update-status"})
public class DoctorServlet extends HttpServlet {

    private AppointmentDAO appointmentDAO = new AppointmentDAO();
    private DoctorDAO doctorDAO = new DoctorDAO();
    private MedicalReportDAO reportDAO = new MedicalReportDAO();
    private PharmacyOrderDAO pharmacyDAO = new PharmacyOrderDAO();
    private LabTestDAO labDAO = new LabTestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isDoctor(req, resp)) return;
        String path = req.getServletPath();
        Doctor doctor = getDoctor(req);
        if (doctor == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        try {
            switch (path) {
                case "/doctor/dashboard":
                    loadDashboard(req, doctor);
                    req.getRequestDispatcher("/jsp/doctor/dashboard.jsp").forward(req, resp);
                    break;
                case "/doctor/appointments":
                    List<Appointment> appointments = appointmentDAO.getAppointmentsByDoctor(doctor.getId());
                    req.setAttribute("appointments", appointments);
                    req.getRequestDispatcher("/jsp/doctor/appointments.jsp").forward(req, resp);
                    break;
                case "/doctor/reports":
                    List<MedicalReport> reports = reportDAO.getReportsByDoctor(doctor.getId());
                    req.setAttribute("reports", reports);
                    req.getRequestDispatcher("/jsp/doctor/reports.jsp").forward(req, resp);
                    break;
                case "/doctor/add-report":
                    String apptId = req.getParameter("appointmentId");
                    if (apptId != null) {
                        Appointment appt = appointmentDAO.getAppointmentById(Integer.parseInt(apptId));
                        req.setAttribute("appointment", appt);
                    }
                    List<Appointment> completable = appointmentDAO.getAppointmentsByDoctor(doctor.getId());
                    req.setAttribute("appointments", completable);
                    req.getRequestDispatcher("/jsp/doctor/add-report.jsp").forward(req, resp);
                    break;
                case "/doctor/availability":
                    List<String[]> availability = doctorDAO.getDoctorAvailability(doctor.getId());
                    req.setAttribute("availability", availability);
                    req.getRequestDispatcher("/jsp/doctor/availability.jsp").forward(req, resp);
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
        if (!isDoctor(req, resp)) return;
        String path = req.getServletPath();
        Doctor doctor = getDoctor(req);

        try {
            switch (path) {
                case "/doctor/add-report":
                    handleAddReport(req, resp, doctor);
                    break;
                case "/doctor/update-status":
                    handleUpdateStatus(req, resp);
                    break;
                case "/doctor/availability":
                    handleUpdateAvailability(req, resp, doctor);
                    break;
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Operation failed: " + e.getMessage());
            req.getRequestDispatcher("/jsp/error.jsp").forward(req, resp);
        }
    }

    private void loadDashboard(HttpServletRequest req, Doctor doctor) throws SQLException {
        List<Appointment> appointments = appointmentDAO.getAppointmentsByDoctor(doctor.getId());
        long todayCount = appointments.stream()
                .filter(a -> {
                    Date today = new Date(System.currentTimeMillis());
                    return a.getAppointmentDate() != null && a.getAppointmentDate().toString().equals(today.toString());
                }).count();
        long pendingCount = appointments.stream().filter(a -> "PENDING".equals(a.getStatus())).count();
        List<MedicalReport> reports = reportDAO.getReportsByDoctor(doctor.getId());
        List<Appointment> recent = appointments.subList(0, Math.min(5, appointments.size()));

        req.setAttribute("appointments", recent);
        req.setAttribute("todayCount", todayCount);
        req.setAttribute("pendingCount", pendingCount);
        req.setAttribute("totalAppointments", appointments.size());
        req.setAttribute("reportCount", reports.size());
        req.setAttribute("doctor", doctor);
    }

    private void handleAddReport(HttpServletRequest req, HttpServletResponse resp, Doctor doctor)
            throws SQLException, IOException, ServletException {
        MedicalReport report = new MedicalReport();
        String apptIdStr = req.getParameter("appointmentId");
        if (apptIdStr != null && !apptIdStr.isEmpty()) {
            report.setAppointmentId(Integer.parseInt(apptIdStr));
        }
        report.setPatientId(Integer.parseInt(req.getParameter("patientId")));
        report.setDoctorId(doctor.getId());
        report.setTitle(req.getParameter("title"));
        report.setDiagnosis(req.getParameter("diagnosis"));
        report.setPrescription(req.getParameter("prescription"));
        report.setReportDate(Date.valueOf(req.getParameter("reportDate")));
        report.setBloodPressure(req.getParameter("bloodPressure"));
        String tempStr = req.getParameter("temperature");
        if (tempStr != null && !tempStr.isEmpty()) report.setTemperature(Double.parseDouble(tempStr));
        String weightStr = req.getParameter("weight");
        if (weightStr != null && !weightStr.isEmpty()) report.setWeight(Double.parseDouble(weightStr));

        if (reportDAO.addReport(report)) {
            // Mark appointment as completed if linked
            if (report.getAppointmentId() > 0) {
                appointmentDAO.updateStatus(report.getAppointmentId(), "COMPLETED");
            }
            
            // Create Pharmacy Order if prescription exists
            if (report.getPrescription() != null && !report.getPrescription().trim().isEmpty()) {
                PharmacyOrder po = new PharmacyOrder();
                po.setReportId(report.getId());
                po.setPatientId(report.getPatientId());
                pharmacyDAO.createOrder(po);
            }

            // Create Lab Tests if ordered
            String labTests = req.getParameter("labTests");
            if (labTests != null && !labTests.trim().isEmpty()) {
                String[] tests = labTests.split(",");
                for (String t : tests) {
                    if (!t.trim().isEmpty()) {
                        LabTest lt = new LabTest();
                        lt.setReportId(report.getId());
                        lt.setPatientId(report.getPatientId());
                        lt.setTestName(t.trim());
                        labDAO.createTestOrder(lt);
                    }
                }
            }

            req.getSession().setAttribute("successMessage", "Medical report added successfully.");
            resp.sendRedirect(req.getContextPath() + "/doctor/reports");
        } else {
            req.setAttribute("error", "Failed to add report.");
            req.getRequestDispatcher("/jsp/doctor/add-report.jsp").forward(req, resp);
        }
    }

    private void handleUpdateStatus(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, IOException {
        int appointmentId = Integer.parseInt(req.getParameter("appointmentId"));
        String status = req.getParameter("status");
        appointmentDAO.updateStatus(appointmentId, status);
        req.getSession().setAttribute("successMessage", "Appointment status updated to " + status);
        resp.sendRedirect(req.getContextPath() + "/doctor/appointments");
    }

    private void handleUpdateAvailability(HttpServletRequest req, HttpServletResponse resp, Doctor doctor)
            throws SQLException, IOException {
        String[] days = {"MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"};
        for (String day : days) {
            String enabled = req.getParameter("enabled_" + day);
            String start = req.getParameter("start_" + day);
            String end = req.getParameter("end_" + day);
            if (start != null && end != null && !start.isEmpty() && !end.isEmpty()) {
                doctorDAO.updateAvailability(doctor.getId(), day, start, end, "on".equals(enabled));
            }
        }
        req.getSession().setAttribute("successMessage", "Availability updated successfully.");
        resp.sendRedirect(req.getContextPath() + "/doctor/availability");
    }

    private Doctor getDoctor(HttpServletRequest req) {
        return (Doctor) req.getSession().getAttribute("doctor");
    }

    private boolean isDoctor(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return false;
        }
        User user = (User) session.getAttribute("user");
        if (!"DOCTOR".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login"); return false;
        }
        return true;
    }
}
