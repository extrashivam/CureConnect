package com.cureconnect.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_URL = "jdbc:mysql://localhost:3306/cureconnect?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String DEFAULT_USERNAME = "root";
    private static final String DEFAULT_PASSWORD = "";

    private static String getUrl() {
        String envUrl = System.getenv("JDBC_DATABASE_URL");
        return (envUrl != null && !envUrl.trim().isEmpty()) ? envUrl : DEFAULT_URL;
    }

    private static String getUsername() {
        String envUser = System.getenv("JDBC_DATABASE_USERNAME");
        return (envUser != null && !envUser.trim().isEmpty()) ? envUser : DEFAULT_USERNAME;
    }

    private static String getPassword() {
        String envPass = System.getenv("JDBC_DATABASE_PASSWORD");
        return (envPass != null) ? envPass : DEFAULT_PASSWORD;
    }

    private static DBConnection instance;
    private Connection connection;

    private DBConnection() {
        try {
            Class.forName(DRIVER);
            this.connection = DriverManager.getConnection(getUrl(), getUsername(), getPassword());
        } catch (ClassNotFoundException | SQLException e) {
            throw new RuntimeException("Failed to connect to database: " + e.getMessage(), e);
        }
    }

    public static Connection getConnection() {
        try {
            Class.forName(DRIVER);
            return DriverManager.getConnection(getUrl(), getUsername(), getPassword());
        } catch (ClassNotFoundException | SQLException e) {
            throw new RuntimeException("Failed to get database connection: " + e.getMessage(), e);
        }
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
