package com.cureconnect.dao;

import com.cureconnect.model.MedicalReport;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicalReportDAO {

    public boolean addReport(MedicalReport report) throws SQLException {
        String sql = "INSERT INTO medical_reports (appointment_id, patient_id, doctor_id, title, diagnosis, prescription, report_date, file_name, file_path, blood_pressure, temperature, weight) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setObject(1, report.getAppointmentId() > 0 ? report.getAppointmentId() : null);
            ps.setInt(2, report.getPatientId());
            ps.setInt(3, report.getDoctorId());
            ps.setString(4, report.getTitle());
            ps.setString(5, report.getDiagnosis());
            ps.setString(6, report.getPrescription());
            ps.setDate(7, report.getReportDate());
            ps.setString(8, report.getFileName());
            ps.setString(9, report.getFilePath());
            ps.setString(10, report.getBloodPressure());
            if (report.getTemperature() != null) ps.setDouble(11, report.getTemperature()); else ps.setNull(11, Types.DECIMAL);
            if (report.getWeight() != null) ps.setDouble(12, report.getWeight()); else ps.setNull(12, Types.DECIMAL);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) report.setId(rs.getInt(1));
                return true;
            }
            return false;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<MedicalReport> getReportsByPatient(int patientId) throws SQLException {
        String sql = "SELECT mr.*, pu.full_name as patient_name, du.full_name as doctor_name, s.name as spec_name " +
                     "FROM medical_reports mr " +
                     "JOIN users pu ON mr.patient_id = pu.id " +
                     "JOIN doctors d ON mr.doctor_id = d.id " +
                     "JOIN users du ON d.user_id = du.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE mr.patient_id = ? ORDER BY mr.report_date DESC";
        return getReports(sql, patientId);
    }

    public List<MedicalReport> getReportsByDoctor(int doctorId) throws SQLException {
        String sql = "SELECT mr.*, pu.full_name as patient_name, du.full_name as doctor_name, s.name as spec_name " +
                     "FROM medical_reports mr " +
                     "JOIN users pu ON mr.patient_id = pu.id " +
                     "JOIN doctors d ON mr.doctor_id = d.id " +
                     "JOIN users du ON d.user_id = du.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE mr.doctor_id = ? ORDER BY mr.report_date DESC";
        return getReports(sql, doctorId);
    }

    public List<MedicalReport> getAllReports() throws SQLException {
        String sql = "SELECT mr.*, pu.full_name as patient_name, du.full_name as doctor_name, s.name as spec_name " +
                     "FROM medical_reports mr " +
                     "JOIN users pu ON mr.patient_id = pu.id " +
                     "JOIN doctors d ON mr.doctor_id = d.id " +
                     "JOIN users du ON d.user_id = du.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "ORDER BY mr.report_date DESC";
        return getReports(sql, -1);
    }

    public MedicalReport getReportById(int id) throws SQLException {
        String sql = "SELECT mr.*, pu.full_name as patient_name, du.full_name as doctor_name, s.name as spec_name " +
                     "FROM medical_reports mr " +
                     "JOIN users pu ON mr.patient_id = pu.id " +
                     "JOIN doctors d ON mr.doctor_id = d.id " +
                     "JOIN users du ON d.user_id = du.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE mr.id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapReport(rs);
            return null;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public int getTotalReports() throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM medical_reports");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
            return 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<MedicalReport> getReports(String sql, int id) throws SQLException {
        Connection conn = null;
        List<MedicalReport> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (id > 0) ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapReport(rs));
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private MedicalReport mapReport(ResultSet rs) throws SQLException {
        MedicalReport r = new MedicalReport();
        r.setId(rs.getInt("id"));
        r.setPatientId(rs.getInt("patient_id"));
        r.setDoctorId(rs.getInt("doctor_id"));
        r.setTitle(rs.getString("title"));
        r.setDiagnosis(rs.getString("diagnosis"));
        r.setPrescription(rs.getString("prescription"));
        r.setReportDate(rs.getDate("report_date"));
        r.setFileName(rs.getString("file_name"));
        r.setFilePath(rs.getString("file_path"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setBloodPressure(rs.getString("blood_pressure"));
        r.setTemperature((Double) rs.getObject("temperature"));
        r.setWeight((Double) rs.getObject("weight"));
        r.setPatientName(rs.getString("patient_name"));
        r.setDoctorName(rs.getString("doctor_name"));
        r.setDoctorSpecialization(rs.getString("spec_name"));
        try { r.setAppointmentId(rs.getInt("appointment_id")); } catch (SQLException ignored) {}
        return r;
    }
}
