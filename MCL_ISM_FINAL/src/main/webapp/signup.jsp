<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sign Up | Inventory System</title>
    <link rel="stylesheet" href="loginstyle.css">
    <style>
        .alert {
            padding: 10px;
            margin-top: 10px;
            border-radius: 5px;
            font-weight: bold;
            text-align: center;
        }
        .alert-success {
            background-color: #d4edda;
            color: #155724;
        }
        .alert-error {
            background-color: #f8d7da;
            color: #721c24;
        }
        select {
            padding: 10px;
            margin-bottom: 10px;
            font-size: 14px;
            width: 100%;
            border-radius: 5px;
            border: 1px solid #ccc;
        }
    </style>
    <script>
        function validateForm() {
            const pswd = document.forms["signupForm"]["pswd"].value;
            if (pswd.length < 6) {
                alert("Password must be at least 6 characters long.");
                return false;
            }
            return true;
        }
    </script>
</head>
<body>
<div class="login-container">
    <img src="images/mcllogo.jpg" alt="Logo" class="logo" />
    <h2>Sign Up to Inventory System</h2>

    <form name="signupForm" action="signupserv" method="post" onsubmit="return validateForm()">
        <input type="text" name="empname" placeholder="Employee Name" required 
            value="<%= request.getParameter("empname") != null ? request.getParameter("empname") : "" %>">

        <input type="text" name="empid" placeholder="Employee Id" required 
            value="<%= request.getParameter("empid") != null ? request.getParameter("empid") : "" %>">

        <input type="text" name="dept" placeholder="Department" required 
            value="<%= request.getParameter("dept") != null ? request.getParameter("dept") : "" %>">

        <input type="email" name="email" placeholder="abc@gmail.com" required 
            value="<%= request.getParameter("email") != null ? request.getParameter("email") : "" %>">

        <input type="password" name="pswd" placeholder="Password" required>

        <!-- Role dropdown -->
        <select name="role" required>
            <option value="">-- Select Role --</option>
            <option value="admin">Admin</option>
            <option value="manager">Manager</option>
            <option value="user">User</option>
        </select>

        <input type="submit" value="Submit">
    </form>

    <%-- Show errors or success messages --%>
    <%
        String error = (String) request.getAttribute("error");
        String message = (String) request.getAttribute("message");
        if (error != null) {
    %>
        <div class="alert alert-error"><%= error %></div>
    <%
        } else if (message != null) {
    %>
        <div class="alert alert-success"><%= message %></div>
    <%
        }
    %>

    <p class="footer">Have an account? <a href="login.jsp">Log In!</a></p>
</div>
</body>
</html>
