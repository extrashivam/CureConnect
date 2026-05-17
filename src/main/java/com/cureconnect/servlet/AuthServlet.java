package com.cureconnect.servlet;

import com.cureconnect.dao.DoctorDAO;
import com.cureconnect.dao.UserDAO;
import com.cureconnect.model.Doctor;
import com.cureconnect.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(name = "AuthServlet", urlPatterns = {"/login", "/register", "/logout"})
public class AuthServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();
    private DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login");
        } else if ("/login".equals(path)) {
            req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
        } else if ("/register".equals(path)) {
            req.getRequestDispatcher("/jsp/register.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            handleLogin(req, resp);
        } else if ("/register".equals(path)) {
            handleRegister(req, resp);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            User user = userDAO.login(email, password);
            if (user != null) {
                HttpSession session = req.getSession();
                session.setAttribute("user", user);
                session.setAttribute("userId", user.getId());
                session.setAttribute("userRole", user.getRole());
                session.setAttribute("userName", user.getFullName());

                // If doctor, load doctor profile
                if ("DOCTOR".equals(user.getRole())) {
                    Doctor doctor = doctorDAO.getDoctorByUserId(user.getId());
                    session.setAttribute("doctor", doctor);
                }

                switch (user.getRole()) {
                    case "ADMIN":
                        resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                        break;
                    case "DOCTOR":
                        resp.sendRedirect(req.getContextPath() + "/doctor/dashboard");
                        break;
                    case "PHARMACIST":
                        resp.sendRedirect(req.getContextPath() + "/pharmacist/dashboard");
                        break;
                    case "LAB_TECHNICIAN":
                        resp.sendRedirect(req.getContextPath() + "/lab/dashboard");
                        break;
                    default:
                        resp.sendRedirect(req.getContextPath() + "/patient/dashboard");
                }
            } else {
                req.setAttribute("error", "Invalid email or password. Please try again.");
                req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String phone = req.getParameter("phone");
        String patientType = req.getParameter("patientType");

        // Validation
        if (!password.equals(confirmPassword)) {
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("/jsp/register.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters.");
            req.getRequestDispatcher("/jsp/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                req.setAttribute("error", "Email already registered. Please login.");
                req.getRequestDispatcher("/jsp/register.jsp").forward(req, resp);
                return;
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPassword(password);
            user.setPhone(phone);
            user.setPatientType(patientType != null ? patientType : "OPD");
            user.setRole("PATIENT");

            userDAO.register(user);
            req.setAttribute("success", "Registration successful! Please login.");
            req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);

        } catch (SQLException e) {
            req.setAttribute("error", "Registration failed: " + e.getMessage());
            req.getRequestDispatcher("/jsp/register.jsp").forward(req, resp);
        }
    }
}
