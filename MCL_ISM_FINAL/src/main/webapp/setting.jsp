<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!"admin".equalsIgnoreCase(role)) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Settings - Inventory System</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-image: url('images/mclbglogo.jpg'); 
            margin: 0;
            padding: 40px;
        }

        h1 {
            text-align: center;
            color: #ffffff;
            margin-bottom: 30px;
        }

        .settings-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            max-width: 1000px;
            margin: auto;
        }

        .setting-card {
            background-color: #ffffff;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            cursor: pointer;
        }

        .setting-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2);
        }

        .setting-titlebox {
            font-size: 20px;
            margin-bottom: 10px;
            color: #000000;
        }
         
        .setting-description {
            font-size: 14px;
            color: #666;
        }

        @media (max-width: 600px) {
            body {
                padding: 20px;
            }

            .setting-card {
                padding: 20px;
            }
        }
    </style>
</head>
<body>

    <h1>Settings</h1>

   <div class="settings-container">
    <div class="setting-card" onclick="location.href='profile.jsp'">
        <div class="setting-titlebox">Profile Settings</div>
        <div class="setting-description">Update name, email, and personal details.</div>
    </div>

    <div class="setting-card" onclick="location.href='notificationSettings.jsp'">
        <div class="setting-titlebox">Notifications</div>
        <div class="setting-description">Manage alerts and notification preferences.</div>
    </div>

    <div class="setting-card" onclick="location.href='privacySettings.jsp'">
        <div class="setting-titlebox">Privacy</div>
        <div class="setting-description">Adjust your privacy and security options.</div>
    </div>

    <div class="setting-card" onclick="location.href='backupSettings.jsp'">
        <div class="setting-titlebox">Backup</div>
        <div class="setting-description">Create and manage system backups.</div>
    </div>
</div>

</body>
</html>
