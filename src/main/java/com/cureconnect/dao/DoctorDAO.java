package com.cureconnect.dao;

import com.cureconnect.model.Doctor;
import com.cureconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DoctorDAO {

    public List<Doctor> getAllDoctors() throws SQLException {
        String sql = "SELECT d.*, u.full_name, u.email, u.phone, s.name as spec_name " +
                     "FROM doctors d JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE u.is_active = TRUE ORDER BY d.rating DESC";
        Connection conn = null;
        List<Doctor> doctors = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) doctors.add(mapDoctor(rs));
            return doctors;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<Doctor> getDoctorsBySpecialization(int specId) throws SQLException {
        String sql = "SELECT d.*, u.full_name, u.email, u.phone, s.name as spec_name " +
                     "FROM doctors d JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE d.specialization_id = ? AND u.is_active = TRUE ORDER BY d.rating DESC";
        Connection conn = null;
        List<Doctor> doctors = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, specId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) doctors.add(mapDoctor(rs));
            return doctors;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public Doctor getDoctorById(int id) throws SQLException {
        String sql = "SELECT d.*, u.full_name, u.email, u.phone, s.name as spec_name " +
                     "FROM doctors d JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE d.id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapDoctor(rs);
            return null;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public Doctor getDoctorByUserId(int userId) throws SQLException {
        String sql = "SELECT d.*, u.full_name, u.email, u.phone, s.name as spec_name " +
                     "FROM doctors d JOIN users u ON d.user_id = u.id " +
                     "JOIN specializations s ON d.specialization_id = s.id " +
                     "WHERE d.user_id = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapDoctor(rs);
            return null;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public List<String[]> getDoctorAvailability(int doctorId) throws SQLException {
        String sql = "SELECT day_of_week, start_time, end_time, slot_duration_minutes " +
                     "FROM doctor_availability WHERE doctor_id = ? AND is_available = TRUE " +
                     "ORDER BY FIELD(day_of_week,'MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY')";
        Connection conn = null;
        List<String[]> slots = new ArrayList<>();
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, doctorId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                slots.add(new String[]{
                    rs.getString("day_of_week"),
                    rs.getString("start_time"),
                    rs.getString("end_time"),
                    String.valueOf(rs.getInt("slot_duration_minutes"))
                });
            }
            return slots;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean isDoctorAvailableOnDay(int doctorId, String dayOfWeek) throws SQLException {
        String sql = "SELECT id FROM doctor_availability WHERE doctor_id = ? AND day_of_week = ? AND is_available = TRUE";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, doctorId);
            ps.setString(2, dayOfWeek.toUpperCase());
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean addDoctor(Doctor doctor) throws SQLException {
        String sql = "INSERT INTO doctors (user_id, specialization_id, qualification, experience_years, consultation_fee, bio) VALUES (?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, doctor.getUserId());
            ps.setInt(2, doctor.getSpecializationId());
            ps.setString(3, doctor.getQualification());
            ps.setInt(4, doctor.getExperienceYears());
            ps.setDouble(5, doctor.getConsultationFee());
            ps.setString(6, doctor.getBio());
            return ps.executeUpdate() > 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public boolean updateAvailability(int doctorId, String day, String start, String end, boolean available) throws SQLException {
        // Check if exists
        String checkSql = "SELECT id FROM doctor_availability WHERE doctor_id = ? AND day_of_week = ?";
        String insertSql = "INSERT INTO doctor_availability (doctor_id, day_of_week, start_time, end_time, is_available) VALUES (?, ?, ?, ?, ?)";
        String updateSql = "UPDATE doctor_availability SET start_time = ?, end_time = ?, is_available = ? WHERE doctor_id = ? AND day_of_week = ?";
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement check = conn.prepareStatement(checkSql);
            check.setInt(1, doctorId);
            check.setString(2, day);
            ResultSet rs = check.executeQuery();
            if (rs.next()) {
                PreparedStatement ps = conn.prepareStatement(updateSql);
                ps.setString(1, start);
                ps.setString(2, end);
                ps.setBoolean(3, available);
                ps.setInt(4, doctorId);
                ps.setString(5, day);
                return ps.executeUpdate() > 0;
            } else {
                PreparedStatement ps = conn.prepareStatement(insertSql);
                ps.setInt(1, doctorId);
                ps.setString(2, day);
                ps.setString(3, start);
                ps.setString(4, end);
                ps.setBoolean(5, available);
                return ps.executeUpdate() > 0;
            }
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    public int getTotalDoctors() throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM doctors");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
            return 0;
        } finally {
            DBConnection.closeConnection(conn);
        }
    }

    private Doctor mapDoctor(ResultSet rs) throws SQLException {
        Doctor doctor = new Doctor();
        doctor.setId(rs.getInt("id"));
        doctor.setUserId(rs.getInt("user_id"));
        doctor.setSpecializationId(rs.getInt("specialization_id"));
        doctor.setSpecializationName(rs.getString("spec_name"));
        doctor.setQualification(rs.getString("qualification"));
        doctor.setExperienceYears(rs.getInt("experience_years"));
        doctor.setConsultationFee(rs.getDouble("consultation_fee"));
        doctor.setBio(rs.getString("bio"));
        doctor.setProfileImage(rs.getString("profile_image"));
        doctor.setRating(rs.getDouble("rating"));
        doctor.setTotalReviews(rs.getInt("total_reviews"));
        doctor.setFullName(rs.getString("full_name"));
        doctor.setEmail(rs.getString("email"));
        doctor.setPhone(rs.getString("phone"));
        return doctor;
    }
}
