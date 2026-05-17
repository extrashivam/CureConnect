package com.cureconnect.dao;

import com.cureconnect.model.Appointment;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AppointmentDAO {

    public boolean bookAppointment(Appointment appt) throws SQLException {
        String sql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, reason, status) VALUES (?, ?, ?, ?, ?, 'PENDING')";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, appt.getPatientId());
            ps.setInt(2, appt.getDoctorId());
            ps.setDate(3, appt.getAppointmentDate());
            ps.setTime(4, appt.getAppointmentTime());
            ps.setString(5, appt.getReason());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) appt.setId(rs.getInt(1));
                return true;
            }
            return false;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean cancelAppointment(int appointmentId, int userId) throws SQLException {
        String sql = "UPDATE appointments SET status = 'CANCELLED' WHERE id = ? AND patient_id = ? AND status != 'COMPLETED'";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, appointmentId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean updateStatus(int appointmentId, String status) throws SQLException {
        String sql = "UPDATE appointments SET status = ? WHERE id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, appointmentId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean updateAppointmentTime(int appointmentId, Date date, Time time, int patientId) throws SQLException {
        String sql = "UPDATE appointments SET appointment_date = ?, appointment_time = ? WHERE id = ? AND patient_id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setDate(1, date);
            ps.setTime(2, time);
            ps.setInt(3, appointmentId);
            ps.setInt(4, patientId);
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<Appointment> getAppointmentsByPatient(int patientId) throws SQLException {
        String sql = "SELECT a.*, u.full_name as doctor_name, s.name as spec_name, d.consultation_fee " +
                     "FROM appointments a JOIN doctors d ON a.doctor_id = d.id " +
                     "JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE a.patient_id = ? ORDER BY a.appointment_date DESC, a.appointment_time DESC";
        return getAppointments(sql, patientId);
    }

    public List<Appointment> getAppointmentsByDoctor(int doctorId) throws SQLException {
        String sql = "SELECT a.*, pu.full_name as patient_name, pu.phone as patient_phone, pu.email as patient_email, " +
                     "u.full_name as doctor_name, s.name as spec_name, d.consultation_fee " +
                     "FROM appointments a JOIN doctors d ON a.doctor_id = d.id " +
                     "JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "JOIN users pu ON a.patient_id = pu.id " +
                     "WHERE a.doctor_id = ? ORDER BY a.appointment_date DESC, a.appointment_time DESC";
        return getAppointmentsWithPatient(sql, doctorId);
    }

    public List<Appointment> getAllAppointments() throws SQLException {
        String sql = "SELECT a.*, pu.full_name as patient_name, pu.phone as patient_phone, pu.email as patient_email, " +
                     "u.full_name as doctor_name, s.name as spec_name, d.consultation_fee " +
                     "FROM appointments a JOIN doctors d ON a.doctor_id = d.id " +
                     "JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "JOIN users pu ON a.patient_id = pu.id " +
                     "ORDER BY a.appointment_date DESC, a.appointment_time DESC";
        return getAppointmentsWithPatient(sql, -1);
    }

    public boolean isSlotBooked(int doctorId, Date date, Time time) throws SQLException {
        String sql = "SELECT id FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND appointment_time = ? AND status != 'CANCELLED'";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, doctorId);
            ps.setDate(2, date);
            ps.setTime(3, time);
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public int getTotalAppointments() throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM appointments");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
            return 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public int getAppointmentCountByStatus(String status) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM appointments WHERE status = ?");
            ps.setString(1, status);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
            return 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public Appointment getAppointmentById(int id) throws SQLException {
        String sql = "SELECT a.*, pu.full_name as patient_name, pu.phone as patient_phone, pu.email as patient_email, " +
                     "u.full_name as doctor_name, s.name as spec_name, d.consultation_fee " +
                     "FROM appointments a JOIN doctors d ON a.doctor_id = d.id " +
                     "JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "JOIN users pu ON a.patient_id = pu.id " +
                     "WHERE a.id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapAppointmentFull(rs);
            return null;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<Appointment> getAppointments(String sql, int id) throws SQLException {
        Connection conn = null;
        List<Appointment> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (id > 0) ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Appointment a = new Appointment();
                a.setId(rs.getInt("id"));
                a.setPatientId(rs.getInt("patient_id"));
                a.setDoctorId(rs.getInt("doctor_id"));
                a.setAppointmentDate(rs.getDate("appointment_date"));
                a.setAppointmentTime(rs.getTime("appointment_time"));
                a.setStatus(rs.getString("status"));
                a.setReason(rs.getString("reason"));
                a.setNotes(rs.getString("notes"));
                a.setCreatedAt(rs.getTimestamp("created_at"));
                a.setDoctorName(rs.getString("doctor_name"));
                a.setDoctorSpecialization(rs.getString("spec_name"));
                a.setConsultationFee(rs.getDouble("consultation_fee"));
                list.add(a);
            }
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private List<Appointment> getAppointmentsWithPatient(String sql, int id) throws SQLException {
        Connection conn = null;
        List<Appointment> list = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            if (id > 0) ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapAppointmentFull(rs));
            return list;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private Appointment mapAppointmentFull(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        a.setAppointmentDate(rs.getDate("appointment_date"));
        a.setAppointmentTime(rs.getTime("appointment_time"));
        a.setStatus(rs.getString("status"));
        a.setReason(rs.getString("reason"));
        a.setNotes(rs.getString("notes"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        a.setDoctorName(rs.getString("doctor_name"));
        a.setDoctorSpecialization(rs.getString("spec_name"));
        a.setConsultationFee(rs.getDouble("consultation_fee"));
        try {
            a.setPatientName(rs.getString("patient_name"));
            a.setPatientPhone(rs.getString("patient_phone"));
            a.setPatientEmail(rs.getString("patient_email"));
        } catch (SQLException ignored) {}
        return a;
    }
}
