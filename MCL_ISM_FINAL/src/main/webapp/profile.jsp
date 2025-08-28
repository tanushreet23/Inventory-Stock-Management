<%@ page import="java.sql.*, util.dbUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>User Settings</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 40px;
            background-color: #f5f7fa;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            background-image: url('images/mclbglogo.jpg'); 
            background-size: cover;
            background-position: center;
        }
        form {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            width: 100%;
            max-width: 500px;
        }
        h2 {
            text-align: center;
            color: #007BFF;
            margin-bottom: 20px;
        }
        label {
            display: block;
            margin: 10px 0 5px;
            font-weight: bold;
        }
        input[type="text"], input[type="password"], input[type="email"] {
            width: 100%;
            padding: 10px;
            margin-bottom: 15px;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            background-color: #007BFF;
            color: white;
            font-weight: bold;
        }
        .btn.delete {
            background-color: #dc3545;
        }
        .button-group {
            display: flex;
            justify-content: space-between;
        }
    </style>
</head>
<body>

<%
    String action = request.getParameter("action");
    String empId = request.getParameter("empId");
    String currentPassword = request.getParameter("currentPassword");
    String newPassword = request.getParameter("newPassword");
    String newName = request.getParameter("newName");
    String newDept = request.getParameter("newDepartment");
    String newEmail = request.getParameter("newEmail");

    if (action != null && empId != null && currentPassword != null) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = dbUtil.getConnection();

            if ("Update Settings".equals(action)) {
                StringBuilder sql = new StringBuilder("UPDATE STOCKMANAGEMENT SET ");
                boolean addComma = false;

                if (newPassword != null && !newPassword.trim().isEmpty()) {
                    sql.append("PASSWORD = ?");
                    addComma = true;
                }
                if (newName != null && !newName.trim().isEmpty()) {
                    if (addComma) sql.append(", ");
                    sql.append("EMPNAME = ?");
                    addComma = true;
                }
                if (newDept != null && !newDept.trim().isEmpty()) {
                    if (addComma) sql.append(", ");
                    sql.append("DEPT = ?");
                    addComma = true;
                }
                if (newEmail != null && !newEmail.trim().isEmpty()) {
                    if (addComma) sql.append(", ");
                    sql.append("EMAIL = ?");
                }

                sql.append(" WHERE EMPID = ? AND PASSWORD = ?");

                ps = conn.prepareStatement(sql.toString());
                int index = 1;
                if (newPassword != null && !newPassword.trim().isEmpty()) ps.setString(index++, newPassword);
                if (newName != null && !newName.trim().isEmpty()) ps.setString(index++, newName);
                if (newDept != null && !newDept.trim().isEmpty()) ps.setString(index++, newDept);
                if (newEmail != null && !newEmail.trim().isEmpty()) ps.setString(index++, newEmail);
                ps.setString(index++, empId);
                ps.setString(index++, currentPassword);

                int rows = ps.executeUpdate();
                out.println("<script>alert('" + rows + " record(s) updated.');</script>");
            } else if ("Delete Account".equals(action)) {
                ps = conn.prepareStatement("DELETE FROM STOCKMANAGEMENT WHERE EMPID = ? AND PASSWORD = ?");
                ps.setString(1, empId);
                ps.setString(2, currentPassword);
                int rows = ps.executeUpdate();
                out.println("<script>alert('" + rows + " record(s) deleted.');</script>");
            }
        } catch (Exception e) {
            out.println("<script>alert('Error: " + e.getMessage() + "');</script>");
        } finally {
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        }
    }
%>

<form name="settingsForm" method="post" action="setting.jsp" onsubmit="return validateForm()">
    <h2>User Settings</h2>
    <label for="empId">Employee ID *</label>
    <input type="text" id="empId" name="empId" required>

    <label for="currentPassword">Current Password *</label>
    <input type="password" id="currentPassword" name="currentPassword" required>

    <label for="newPassword">New Password (optional)</label>
    <input type="password" id="newPassword" name="newPassword" placeholder="Min 6 characters">

    <label for="newName">Update Name (optional)</label>
    <input type="text" id="newName" name="newName">

    <label for="newDepartment">Update Department (optional)</label>
    <input type="text" id="newDepartment" name="newDepartment">

    <label for="newEmail">Update Email (optional)</label>
    <input type="email" id="newEmail" name="newEmail">

    <div class="button-group">
        <input type="submit" name="action" value="Update Settings" class="btn">
        <input type="submit" name="action" value="Delete Account" class="btn delete" onclick="return confirmDelete()">
    </div>
</form>

<script>
    function validateForm() {
        const form = document.forms["settingsForm"];
        const empId = form["empId"].value.trim();
        const currentPassword = form["currentPassword"].value.trim();
        const newPassword = form["newPassword"].value.trim();
        const newEmail = form["newEmail"].value.trim();
        const newName = form["newName"].value.trim();
        const newDepartment = form["newDepartment"].value.trim();

        if (empId === "" || currentPassword === "") {
            alert("Employee ID and Current Password are required.");
            return false;
        }

        if (newPassword && newPassword.length < 6) {
            alert("New password must be at least 6 characters.");
            return false;
        }

        if (newEmail) {
            const emailPattern = /^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$/;
            if (!emailPattern.test(newEmail)) {
                alert("Please enter a valid email.");
                return false;
            }
        }

        if (!newPassword && !newEmail && !newName && !newDepartment && form["action"].value === "Update Settings") {
            alert("Please provide at least one field to update.");
            return false;
        }

        return true;
    }

    function confirmDelete() {
        return confirm("Are you sure you want to delete your account? This action cannot be undone.");
    }
</script>
</body>
</html>
