# 🏥 CureConnect — Hospital Appointment System

A full-stack web application for scheduling hospital appointments, built with **Java**, **JSP/Servlets**, and **MySQL**.

---

## 📋 Table of Contents
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Setup Instructions](#setup-instructions)
- [User Roles & Credentials](#user-roles)
- [Core Functionalities](#core-functionalities)

---

## ✨ Features

### Patient Portal
- 📅 Book appointments with any registered doctor
- ❌ Cancel upcoming appointments
- 📋 View all personal medical reports and prescriptions
- 🔍 Browse and search for doctors by name/specialization
- 📊 Dashboard with health overview stats

### Doctor Portal
- 🗓️ View all patient appointments
- ✅ Confirm or reject pending appointments
- 📝 Write medical reports (diagnosis + prescription)
- 🕒 Manage weekly availability schedule (day + time slots)
- 📊 Dashboard with today's appointments & pending count

### Admin Portal
- 👁️ Full system overview dashboard
- ➕ Register new doctors with specialization & profile
- 📅 View and update all appointment statuses
- 👥 View all registered patients
- 📋 View all medical reports system-wide

---

## 🛠️ Tech Stack

| Layer        | Technology                      |
|-------------|----------------------------------|
| Language     | Java 11                         |
| Frontend     | JSP, JSTL, HTML5, CSS3, JS      |
| Backend      | Java Servlets (Jakarta EE)      |
| Database     | MySQL 8.x                       |
| Build Tool   | Apache Maven                    |
| Server       | Apache Tomcat 9.x               |
| Security     | BCrypt password hashing (jBCrypt)|
| JSON         | Gson                            |

---

## 📁 Project Structure

```
CureConnect/
├── pom.xml
└── src/main/
    ├── java/com/cureconnect/
    │   ├── model/
    │   │   ├── User.java
    │   │   ├── Doctor.java
    │   │   ├── Appointment.java
    │   │   └── MedicalReport.java
    │   ├── dao/
    │   │   ├── UserDAO.java
    │   │   ├── DoctorDAO.java
    │   │   ├── AppointmentDAO.java
    │   │   └── MedicalReportDAO.java
    │   ├── servlet/
    │   │   ├── AuthServlet.java       # /login, /register, /logout
    │   │   ├── PatientServlet.java    # /patient/*
    │   │   ├── DoctorServlet.java     # /doctor/*
    │   │   └── AdminServlet.java      # /admin/*
    │   └── util/
    │       └── DBConnection.java
    ├── resources/
    │   └── schema.sql
    └── webapp/
        ├── index.jsp                  # Landing page
        ├── css/style.css
        ├── WEB-INF/web.xml
        └── jsp/
            ├── login.jsp
            ├── register.jsp
            ├── sidebar.jsp            # Shared navigation include
            ├── error.jsp
            ├── 404.jsp
            ├── patient/
            │   ├── dashboard.jsp
            │   ├── appointments.jsp
            │   ├── book-appointment.jsp
            │   ├── reports.jsp
            │   └── doctors.jsp
            ├── doctor/
            │   ├── dashboard.jsp
            │   ├── appointments.jsp
            │   ├── add-report.jsp
            │   ├── reports.jsp
            │   └── availability.jsp
            └── admin/
                ├── dashboard.jsp
                ├── appointments.jsp
                ├── doctors.jsp
                ├── add-doctor.jsp
                ├── patients.jsp
                └── reports.jsp
```

---

## ⚙️ Setup Instructions

### Prerequisites
- Java 11 or higher
- Apache Maven 3.6+
- Apache Tomcat 9.x
- MySQL 8.x
- Any IDE (IntelliJ IDEA / Eclipse recommended)

---

### Step 1 — Configure MySQL

```sql
-- Run the schema file
mysql -u root -p < src/main/resources/schema.sql
```

Or open MySQL Workbench / phpMyAdmin and paste the contents of `schema.sql`.

---

### Step 2 — Update Database Credentials

Open `src/main/java/com/cureconnect/util/DBConnection.java` and update:

```java
private static final String URL      = "jdbc:mysql://localhost:3306/cureconnect?...";
private static final String USERNAME = "root";
private static final String PASSWORD = "your_actual_password_here"; // ← Change this
```

---

### Step 3 — Build the Project

```bash
cd CureConnect
mvn clean package
```

This generates `target/CureConnect.war`.

---

### Step 4 — Deploy to Tomcat

**Option A — Copy WAR:**
```bash
cp target/CureConnect.war $TOMCAT_HOME/webapps/
# Start Tomcat
$TOMCAT_HOME/bin/startup.sh   # Linux/Mac
$TOMCAT_HOME/bin/startup.bat  # Windows
```

**Option B — Maven Tomcat Plugin:**
```bash
mvn tomcat7:run
```

---

### Step 5 — Access the Application

Open your browser and go to:
```
http://localhost:8080/CureConnect/
```

---

## 👤 User Roles & Demo Credentials

> **All demo accounts use password: `doctor123`**

| Role    | Email                             | Password   |
|---------|-----------------------------------|------------|
| Admin   | admin@cureconnect.com             | doctor123  |
| Doctor  | arjun.sharma@cureconnect.com      | doctor123  |
| Doctor  | priya.mehta@cureconnect.com       | doctor123  |
| Patient | raj.kumar@gmail.com               | doctor123  |

> New patients can self-register at `/register`

---

## 🔧 Core Functionalities

### Book Appointment Flow
1. Patient logs in → navigates to **Book Appointment**
2. Selects a doctor from the list
3. Picks a date and available time slot
4. Submits with reason for visit
5. Appointment is created with `PENDING` status

### Cancel Appointment
- Patient can cancel any `PENDING` or `CONFIRMED` appointment from their appointments page
- Status changes to `CANCELLED`

### Doctor Availability Tracking
- Doctor sets their availability per day of the week (Mon–Sun)
- Enables/disables specific days with toggles
- Sets start and end times per day
- Available slots are shown to patients during booking

### Medical Report Storage
- Doctor selects a confirmed appointment → clicks `+ Report`
- Fills in: title, diagnosis, and prescription
- On save, appointment is automatically marked `COMPLETED`
- Patient can view all their reports in their portal
- Admin can see all reports system-wide

### Admin Controls
- Can register new doctors with all profile details
- Can override appointment status for any appointment
- Gets full visibility across all patients, doctors, and reports

---

## 🗄️ Database Schema (ERD Summary)

```
users (id, full_name, email, password, phone, role, is_active)
    ↓
doctors (id, user_id→users, specialization_id→specializations, qualification, experience_years, consultation_fee, rating)
    ↓
doctor_availability (id, doctor_id→doctors, day_of_week, start_time, end_time, is_available)
    ↓
appointments (id, patient_id→users, doctor_id→doctors, appointment_date, appointment_time, status, reason)
    ↓
medical_reports (id, appointment_id→appointments, patient_id→users, doctor_id→doctors, title, diagnosis, prescription, report_date)

specializations (id, name, description)
```

---

## 🔒 Security Features
- BCrypt password hashing (strength 12)
- Session-based authentication
- Role-based access control (RBAC) on every servlet
- SQL injection prevention via `PreparedStatement`
- Session invalidation on logout

---

## 📦 Maven Dependencies
| Dependency              | Version | Purpose                    |
|------------------------|---------|----------------------------|
| javax.servlet-api      | 4.0.1   | Servlet container          |
| javax.servlet.jsp-api  | 2.3.3   | JSP support                |
| jstl                   | 1.2     | JSP tag library            |
| mysql-connector-java   | 8.0.33  | MySQL JDBC driver          |
| jbcrypt                | 0.4     | Password hashing           |
| commons-fileupload     | 1.5     | File upload support        |
| gson                   | 2.10.1  | JSON processing            |

---

*Built with ❤️ using Java · JSP/Servlets · MySQL*
