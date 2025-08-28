<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>Issue Success</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f4f4;
            padding: 40px;
        }
        .box {
            max-width: 600px;
            margin: auto;
            background: #ffffff;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 12px rgba(0,0,0,0.1);
            text-align: center;
        }
        h2 {
            color: #28a745;
        }
        .btn {
            display: inline-block;
            margin-top: 20px;
            background: #007bff;
            color: white;
            padding: 10px 18px;
            text-decoration: none;
            border-radius: 5px;
        }
        .btn:hover {
            background: #0056b3;
        }
    </style>
</head>
<body>
<%
    String transactionId = (String) session.getAttribute("lastIssueTransactionId");
    if (transactionId == null) {
        transactionId = "UNKNOWN";
    }
%>

<div class="box">
    <h2>Item Issued Successfully!</h2>
    <p>Your transaction ID is:</p>
    <h3><%= transactionId %></h3>

    <a class="btn" href="receipt.jsp?transactionId=<%= transactionId %>">View Receipt</a>
    <br><br>
    <a class="btn" href="issueitem.jsp">Issue Another Item</a>
</div>

</body>
</html>
