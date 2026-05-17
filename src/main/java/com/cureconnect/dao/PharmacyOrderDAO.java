package com.cureconnect.dao;

import com.cureconnect.model.PharmacyOrder;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PharmacyOrderDAO {

    public boolean createOrder(PharmacyOrder order) throws SQLException {
        String sql = "INSERT INTO pharmacy_orders (report_id, patient_id, status) VALUES (?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, order.getReportId());
            ps.setInt(2, order.getPatientId());
            ps.setString(3, "PENDING");
            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) order.setId(rs.getInt(1));
                return true;
            }
            return false;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<PharmacyOrder> getAllOrders() throws SQLException {
        String sql = "SELECT po.*, u.full_name as patient_name, mr.prescription FROM pharmacy_orders po JOIN users u ON po.patient_id = u.id JOIN medical_reports mr ON po.report_id = mr.id ORDER BY po.created_at DESC";
        return getOrders(sql, -1);
    }

    public boolean markAsDispensed(int orderId) throws SQLException {
        String sql = "UPDATE pharmacy_orders SET status = 'DISPENSED' WHERE id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, orderId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<PharmacyOrder> getOrders(String sql, int paramId) throws SQLException {
        Connection conn = null;
        List<PharmacyOrder> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (paramId > 0) ps.setInt(1, paramId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                PharmacyOrder o = new PharmacyOrder();
                o.setId(rs.getInt("id"));
                o.setReportId(rs.getInt("report_id"));
                o.setPatientId(rs.getInt("patient_id"));
                o.setStatus(rs.getString("status"));
                o.setCreatedAt(rs.getTimestamp("created_at"));
                try { o.setPatientName(rs.getString("patient_name")); } catch(SQLException ignored) {}
                try { o.setPrescription(rs.getString("prescription")); } catch(SQLException ignored) {}
                list.add(o);
            }
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
}
