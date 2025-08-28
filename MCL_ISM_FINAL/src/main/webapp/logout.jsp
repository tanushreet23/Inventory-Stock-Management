<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session != null && !session.isNew()) {
        session.invalidate();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="refresh" content="2;URL=login.jsp">
    <title>Logging out...</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f0f4f8;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            color: #2c3e50;
            animation: fadeIn 2s ease-in-out;
            background-image: url('images/mclbglogo.jpg');
        }

        .message {
            font-size: 22px;
            text-align: center;
            background-color: #ffffff;
            padding: 30px 50px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>
    <div class="message">
        ✅ You have been successfully logged out.<br>
        🔁 Redirecting to login page...
    </div>
</body>
</html>
