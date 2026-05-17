package com.cureconnect.servlet;

import com.cureconnect.dao.PharmacyOrderDAO;
import com.cureconnect.model.PharmacyOrder;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "PharmacyServlet", urlPatterns = {"/pharmacist/dashboard", "/pharmacist/dispense"})
public class PharmacyServlet extends HttpServlet {

    private PharmacyOrderDAO pharmacyOrderDAO = new PharmacyOrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"PHARMACIST".equals(session.getAttribute("userRole"))) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/pharmacist/dashboard".equals(path)) {
            try {
                List<PharmacyOrder> orders = pharmacyOrderDAO.getAllOrders();
                req.setAttribute("orders", orders);
                req.getRequestDispatcher("/jsp/pharmacist/dashboard.jsp").forward(req, resp);
            } catch (SQLException e) {
                req.setAttribute("error", "Database error: " + e.getMessage());
                req.getRequestDispatcher("/jsp/pharmacist/dashboard.jsp").forward(req, resp);
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"PHARMACIST".equals(session.getAttribute("userRole"))) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/pharmacist/dispense".equals(path)) {
            try {
                int orderId = Integer.parseInt(req.getParameter("orderId"));
                pharmacyOrderDAO.markAsDispensed(orderId);
                resp.sendRedirect(req.getContextPath() + "/pharmacist/dashboard?success=dispensed");
            } catch (SQLException | NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/pharmacist/dashboard?error=failed");
            }
        }
    }
}
