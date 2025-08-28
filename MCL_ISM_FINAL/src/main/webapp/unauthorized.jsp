<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Access Denied</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #ffecec;
            color: #a94442;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            background-image: url('images/mclbglogo.jpg');
        }
        .message {
            background-color: #fff0f0;
            padding: 30px;
            border-radius: 10px;
            border: 2px solid #f5c6cb;
            text-align: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body>
    <div class="message">
        <h2>🚫 Access Denied</h2>
        <p>You do not have permission to view this page.</p>
        <a href="home.jsp">🔙 Back to Home</a>
    </div>
</body>
</html>
