package com.cureconnect.model;

import java.sql.Timestamp;

public class LabTest {
    private int id;
    private int reportId;
    private int patientId;
    private String testName;
    private String result;
    private String status; // PENDING, COMPLETED
    private Timestamp createdAt;

    // Joins
    private String patientName;
    private String doctorName;

    public LabTest() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }

    public int getPatientId() { return patientId; }
    public void setPatientId(int patientId) { this.patientId = patientId; }

    public String getTestName() { return testName; }
    public void setTestName(String testName) { this.testName = testName; }

    public String getResult() { return result; }
    public void setResult(String result) { this.result = result; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getPatientName() { return patientName; }
    public void setPatientName(String patientName) { this.patientName = patientName; }

    public String getDoctorName() {
        if (doctorName != null && doctorName.startsWith("Dr. ")) {
            return doctorName.substring(4);
        }
        return doctorName;
    }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }
}
