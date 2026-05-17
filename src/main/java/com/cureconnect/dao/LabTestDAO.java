package com.cureconnect.dao;

import com.cureconnect.model.LabTest;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LabTestDAO {

    public boolean createTestOrder(LabTest labTest) throws SQLException {
        String sql = "INSERT INTO lab_tests (report_id, patient_id, test_name, status) VALUES (?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, labTest.getReportId());
            ps.setInt(2, labTest.getPatientId());
            ps.setString(3, labTest.getTestName());
            ps.setString(4, "PENDING");
            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) labTest.setId(rs.getInt(1));
                return true;
            }
            return false;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<LabTest> getAllTestOrders() throws SQLException {
        String sql = "SELECT lt.*, u.full_name as patient_name, du.full_name as doctor_name FROM lab_tests lt " +
                     "JOIN users u ON lt.patient_id = u.id " +
                     "JOIN medical_reports mr ON lt.report_id = mr.id " +
                     "JOIN doctors d ON mr.doctor_id = d.id " +
                     "JOIN users du ON d.user_id = du.id " +
                     "ORDER BY lt.created_at DESC";
        return getTests(sql, -1);
    }

    public boolean updateTestResult(int testId, String result) throws SQLException {
        String sql = "UPDATE lab_tests SET result = ?, status = 'COMPLETED' WHERE id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, result);
            ps.setInt(2, testId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<LabTest> getTests(String sql, int paramId) throws SQLException {
        Connection conn = null;
        List<LabTest> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (paramId > 0) ps.setInt(1, paramId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                LabTest lt = new LabTest();
                lt.setId(rs.getInt("id"));
                lt.setReportId(rs.getInt("report_id"));
                lt.setPatientId(rs.getInt("patient_id"));
                lt.setTestName(rs.getString("test_name"));
                lt.setResult(rs.getString("result"));
                lt.setStatus(rs.getString("status"));
                lt.setCreatedAt(rs.getTimestamp("created_at"));
                try { lt.setPatientName(rs.getString("patient_name")); } catch(SQLException ignored) {}
                try { lt.setDoctorName(rs.getString("doctor_name")); } catch(SQLException ignored) {}
                list.add(lt);
            }
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }
}
