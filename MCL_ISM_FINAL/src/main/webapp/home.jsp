<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role) || "user".equalsIgnoreCase(role))) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
%>

<!DOCTYPE HTML>
<html>
<head>
    <meta charset="UTF-8">
    <title>Welcome - Inventory Dashboard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-image: url('images/mclbglogo.jpg');
            background-size: cover;
            background-position: center;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            animation: fadeInBody 1s ease-in-out forwards;
            overflow: hidden;
        }

        .welcome-box {
            background-color: rgba(255, 255, 255, 0.9);
            padding: 40px;
            border-radius: 15px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            max-width: 600px;
            animation: fadeInContent 1s ease-out forwards;
        }

        h1 {
            margin-bottom: 20px;
            color: #2c3e50;
        }

        p {
            font-size: 18px;
            color: #555;
        }

        @keyframes fadeInBody {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        @keyframes fadeInContent {
            from { transform: translateY(20px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
    </style>
</head>
<body>
    <div class="welcome-box">
        <h1>Welcome, <%= empid %>!</h1>
        <p>Your Role: <strong><%= role.toUpperCase() %></strong></p>

        <%
            if ("admin".equalsIgnoreCase(role)) {
        %>
            <p>You have full access to manage users, stock, and system settings.</p>
        <%
            } else if ("manager".equalsIgnoreCase(role)) {
        %>
            <p>You can manage stock, issue items, and view receipts and reports.</p>
        <%
            } else {
        %>
            <p>You can issue items and view receipts.</p>
        <%
            }
        %>
    </div>
</body>
</html>
