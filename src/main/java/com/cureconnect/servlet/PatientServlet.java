package com.cureconnect.servlet;

import com.cureconnect.dao.AppointmentDAO;
import com.cureconnect.dao.DoctorDAO;
import com.cureconnect.dao.MedicalReportDAO;
import com.cureconnect.model.Appointment;
import com.cureconnect.model.Doctor;
import com.cureconnect.model.MedicalReport;
import com.cureconnect.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.util.List;

@WebServlet(urlPatterns = {"/patient/dashboard", "/patient/appointments", "/patient/book",
        "/patient/cancel", "/patient/reschedule", "/patient/reports", "/patient/doctors"})
public class PatientServlet extends HttpServlet {

    private AppointmentDAO appointmentDAO = new AppointmentDAO();
    private DoctorDAO doctorDAO = new DoctorDAO();
    private MedicalReportDAO reportDAO = new MedicalReportDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isPatient(req, resp)) return;

        String path = req.getServletPath();
        User user = (User) req.getSession().getAttribute("user");

        try {
            switch (path) {
                case "/patient/dashboard":
                    loadDashboard(req, user);
                    req.getRequestDispatcher("/jsp/patient/dashboard.jsp").forward(req, resp);
                    break;
                case "/patient/appointments":
                    List<Appointment> appointments = appointmentDAO.getAppointmentsByPatient(user.getId());
                    req.setAttribute("appointments", appointments);
                    req.getRequestDispatcher("/jsp/patient/appointments.jsp").forward(req, resp);
                    break;
                case "/patient/book":
                    loadBookingPage(req);
                    req.getRequestDispatcher("/jsp/patient/book-appointment.jsp").forward(req, resp);
                    break;
                case "/patient/reports":
                    List<MedicalReport> reports = reportDAO.getReportsByPatient(user.getId());
                    req.setAttribute("reports", reports);
                    req.getRequestDispatcher("/jsp/patient/reports.jsp").forward(req, resp);
                    break;
                case "/patient/doctors":
                    List<Doctor> doctors = doctorDAO.getAllDoctors();
                    req.setAttribute("doctors", doctors);
                    req.getRequestDispatcher("/jsp/patient/doctors.jsp").forward(req, resp);
                    break;
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Error loading data: " + e.getMessage());
            req.getRequestDispatcher("/jsp/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isPatient(req, resp)) return;

        String path = req.getServletPath();
        User user = (User) req.getSession().getAttribute("user");

        try {
            if ("/patient/book".equals(path)) {
                handleBooking(req, resp, user);
            } else if ("/patient/cancel".equals(path)) {
                handleCancel(req, resp, user);
            } else if ("/patient/reschedule".equals(path)) {
                handleReschedule(req, resp, user);
            }
        } catch (Exception e) {
            req.setAttribute("error", "Operation failed: " + e.getMessage());
            req.getRequestDispatcher("/jsp/error.jsp").forward(req, resp);
        }
    }

    private void loadDashboard(HttpServletRequest req, User user) throws SQLException {
        List<Appointment> appointments = appointmentDAO.getAppointmentsByPatient(user.getId());
        long upcomingCount = appointments.stream()
                .filter(a -> "PENDING".equals(a.getStatus()) || "CONFIRMED".equals(a.getStatus()))
                .count();
        long completedCount = appointments.stream()
                .filter(a -> "COMPLETED".equals(a.getStatus()))
                .count();
        List<MedicalReport> reports = reportDAO.getReportsByPatient(user.getId());
        List<Appointment> recentAppointments = appointments.subList(0, Math.min(5, appointments.size()));

        req.setAttribute("appointments", recentAppointments);
        req.setAttribute("upcomingCount", upcomingCount);
        req.setAttribute("completedCount", completedCount);
        req.setAttribute("reportCount", reports.size());
        req.setAttribute("totalDoctors", doctorDAO.getTotalDoctors());
    }

    private void loadBookingPage(HttpServletRequest req) throws SQLException {
        String specId = req.getParameter("specId");
        String doctorId = req.getParameter("doctorId");
        List<Doctor> doctors;

        if (specId != null && !specId.isEmpty()) {
            doctors = doctorDAO.getDoctorsBySpecialization(Integer.parseInt(specId));
        } else {
            doctors = doctorDAO.getAllDoctors();
        }

        req.setAttribute("doctors", doctors);

        if (doctorId != null && !doctorId.isEmpty()) {
            Doctor selectedDoctor = doctorDAO.getDoctorById(Integer.parseInt(doctorId));
            req.setAttribute("selectedDoctor", selectedDoctor);
            List<String[]> availability = doctorDAO.getDoctorAvailability(Integer.parseInt(doctorId));
            req.setAttribute("availability", availability);
        }
    }

    private void handleBooking(HttpServletRequest req, HttpServletResponse resp, User user)
            throws SQLException, IOException, ServletException {
        try {
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            String dateStr = req.getParameter("appointmentDate");
            String timeStr = req.getParameter("appointmentTime");
            String reason = req.getParameter("reason");

            Date date = Date.valueOf(dateStr);
            Time time = Time.valueOf(timeStr + ":00");

            if (appointmentDAO.isSlotBooked(doctorId, date, time)) {
                req.setAttribute("error", "This time slot is already booked. Please choose another.");
                loadBookingPage(req);
                req.getRequestDispatcher("/jsp/patient/book-appointment.jsp").forward(req, resp);
                return;
            }

            Appointment appt = new Appointment();
            appt.setPatientId(user.getId());
            appt.setDoctorId(doctorId);
            appt.setAppointmentDate(date);
            appt.setAppointmentTime(time);
            appt.setReason(reason);

            if (appointmentDAO.bookAppointment(appt)) {
                req.getSession().setAttribute("successMessage", "Appointment booked successfully! ID: #" + appt.getId());
                resp.sendRedirect(req.getContextPath() + "/patient/appointments");
            } else {
                req.setAttribute("error", "Booking failed. Please try again.");
                loadBookingPage(req);
                req.getRequestDispatcher("/jsp/patient/book-appointment.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("error", "Invalid data: " + e.getMessage());
            loadBookingPage(req);
            req.getRequestDispatcher("/jsp/patient/book-appointment.jsp").forward(req, resp);
        }
    }

    private void handleCancel(HttpServletRequest req, HttpServletResponse resp, User user)
            throws SQLException, IOException {
        String apptIdStr = req.getParameter("appointmentId");
        System.out.println("[PatientServlet] handleCancel called with appointmentId: " + apptIdStr + " and user ID: " + (user != null ? user.getId() : "null"));
        int appointmentId = Integer.parseInt(apptIdStr);
        boolean success = appointmentDAO.cancelAppointment(appointmentId, user.getId());
        System.out.println("[PatientServlet] cancelAppointment success status: " + success);
        if (success) {
            req.getSession().setAttribute("successMessage", "Appointment cancelled successfully.");
        } else {
            req.getSession().setAttribute("errorMessage", "Could not cancel appointment.");
        }
        resp.sendRedirect(req.getContextPath() + "/patient/appointments");
    }

    private void handleReschedule(HttpServletRequest req, HttpServletResponse resp, User user)
            throws SQLException, IOException {
        int appointmentId = Integer.parseInt(req.getParameter("appointmentId"));
        int doctorId = Integer.parseInt(req.getParameter("doctorId"));
        String dateStr = req.getParameter("newDate");
        String timeStr = req.getParameter("newTime");

        Date date = Date.valueOf(dateStr);
        Time time = Time.valueOf(timeStr + ":00");

        if (appointmentDAO.isSlotBooked(doctorId, date, time)) {
            req.getSession().setAttribute("errorMessage", "This time slot is already booked. Please choose another.");
        } else {
            if (appointmentDAO.updateAppointmentTime(appointmentId, date, time, user.getId())) {
                req.getSession().setAttribute("successMessage", "Appointment rescheduled successfully.");
            } else {
                req.getSession().setAttribute("errorMessage", "Failed to reschedule appointment.");
            }
        }
        resp.sendRedirect(req.getContextPath() + "/patient/appointments");
    }

    private boolean isPatient(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return false;
        }
        User user = (User) session.getAttribute("user");
        if (!"PATIENT".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return false;
        }
        return true;
    }
}
