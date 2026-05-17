package com.cureconnect.servlet;

import com.cureconnect.dao.LabTestDAO;
import com.cureconnect.model.LabTest;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "LabServlet", urlPatterns = {"/lab/dashboard", "/lab/updateResult"})
public class LabServlet extends HttpServlet {

    private LabTestDAO labTestDAO = new LabTestDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"LAB_TECHNICIAN".equals(session.getAttribute("userRole"))) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/lab/dashboard".equals(path)) {
            try {
                List<LabTest> tests = labTestDAO.getAllTestOrders();
                req.setAttribute("tests", tests);
                req.getRequestDispatcher("/jsp/lab/dashboard.jsp").forward(req, resp);
            } catch (SQLException e) {
                req.setAttribute("error", "Database error: " + e.getMessage());
                req.getRequestDispatcher("/jsp/lab/dashboard.jsp").forward(req, resp);
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"LAB_TECHNICIAN".equals(session.getAttribute("userRole"))) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/lab/updateResult".equals(path)) {
            try {
                int testId = Integer.parseInt(req.getParameter("testId"));
                String result = req.getParameter("result");
                labTestDAO.updateTestResult(testId, result);
                resp.sendRedirect(req.getContextPath() + "/lab/dashboard?success=updated");
            } catch (SQLException | NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/lab/dashboard?error=failed");
            }
        }
    }
}
