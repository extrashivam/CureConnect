package com.cureconnect.dao;

import com.cureconnect.model.Bill;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BillDAO {

    public boolean createBill(Bill bill) throws SQLException {
        String sql = "INSERT INTO bills (patient_id, appointment_id, subtotal, tax, discount, net_amount, payment_status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, bill.getPatientId());
            if (bill.getAppointmentId() > 0) ps.setInt(2, bill.getAppointmentId()); else ps.setNull(2, Types.INTEGER);
            ps.setDouble(3, bill.getSubtotal());
            ps.setDouble(4, bill.getTax());
            ps.setDouble(5, bill.getDiscount());
            ps.setDouble(6, bill.getNetAmount());
            ps.setString(7, bill.getPaymentStatus() != null ? bill.getPaymentStatus() : "PENDING");
            
            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) bill.setId(rs.getInt(1));
                return true;
            }
            return false;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<Bill> getAllBills() throws SQLException {
        String sql = "SELECT b.*, u.full_name as patient_name FROM bills b JOIN users u ON b.patient_id = u.id ORDER BY b.created_at DESC";
        return getBills(sql, -1);
    }

    public List<Bill> getBillsByPatient(int patientId) throws SQLException {
        String sql = "SELECT b.*, u.full_name as patient_name FROM bills b JOIN users u ON b.patient_id = u.id WHERE b.patient_id = ? ORDER BY b.created_at DESC";
        return getBills(sql, patientId);
    }

    public boolean markAsPaid(int billId) throws SQLException {
        String sql = "UPDATE bills SET payment_status = 'PAID' WHERE id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, billId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<Bill> getBills(String sql, int paramId) throws SQLException {
        Connection conn = null;
        List<Bill> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (paramId > 0) ps.setInt(1, paramId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapBill(rs));
            }
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private Bill mapBill(ResultSet rs) throws SQLException {
        Bill b = new Bill();
        b.setId(rs.getInt("id"));
        b.setPatientId(rs.getInt("patient_id"));
        b.setAppointmentId(rs.getInt("appointment_id"));
        b.setSubtotal(rs.getDouble("subtotal"));
        b.setTax(rs.getDouble("tax"));
        b.setDiscount(rs.getDouble("discount"));
        b.setNetAmount(rs.getDouble("net_amount"));
        b.setPaymentStatus(rs.getString("payment_status"));
        b.setCreatedAt(rs.getTimestamp("created_at"));
        try { b.setPatientName(rs.getString("patient_name")); } catch(SQLException ignored) {}
        return b;
    }
}
