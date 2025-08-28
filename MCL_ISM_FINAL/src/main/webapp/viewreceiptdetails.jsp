<!-- Previous imports and setup -->
<%@ page import="java.sql.*" %>
<%@ page import="util.dbUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String transactionId = request.getParameter("transactionId");

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    String description = "";
    Timestamp issueTime = null;
    String errorMessage = null;
    String notFoundMessage = null;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Receipt Details</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f8f9fa url('images/mclbglogo.jpg') no-repeat center center fixed;
            background-size: cover;
            padding: 20px;
        }
        .receipt-container {
            max-width: 900px;
            margin: auto;
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        h2 {
            text-align: center;
            color: #333;
        }
        p {
            font-size: 16px;
            margin: 6px 0;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th, td {
            padding: 10px;
            border: 1px solid #ccc;
            text-align: center;
        }
        th {
            background: #007bff;
            color: white;
        }
        .btn-print, .btn-back {
            margin-top: 20px;
            padding: 10px 18px;
            font-size: 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
        }
        .btn-print {
            background: #28a745;
            color: white;
        }
        .btn-print:hover {
            background: #218838;
        }
        .btn-back {
            background: #6c757d;
            color: white;
            margin-left: 10px;
        }
        .btn-back:hover {
            background: #5a6268;
        }
        @media print {
            .btn-print, .btn-back {
                display: none;
            }
        }
    </style>
</head>
<body>
<div class="receipt-container">
    <h2>Issued Receipt Details</h2>

<%
    if (transactionId != null && !transactionId.trim().isEmpty()) {
        try {
            conn = dbUtil.getConnection();

            String headerSql = "SELECT DESCRIPTION, ISSUE_TIME FROM ISSUEITEM WHERE TRANSACTION_ID = ? AND ROWNUM = 1";
            ps = conn.prepareStatement(headerSql);
            ps.setString(1, transactionId);
            rs = ps.executeQuery();
            if (rs.next()) {
                description = rs.getString("DESCRIPTION");
                issueTime = rs.getTimestamp("ISSUE_TIME");
            }
            rs.close();
            ps.close();

            String detailSql = "SELECT NAME, BRAND, MODEL, QUANTITY FROM ISSUEITEM WHERE TRANSACTION_ID = ?";
            ps = conn.prepareStatement(detailSql);
            ps.setString(1, transactionId);
            rs = ps.executeQuery();
%>

    <p><strong>Transaction ID:</strong> <%= transactionId %></p>
    <p><strong>Issue Time:</strong> <%= issueTime != null ? issueTime.toString() : "N/A" %></p>
    <p><strong>Issued By / Description:</strong> <%= description != null && !description.trim().isEmpty() ? description : "N/A" %></p>

    <table>
        <thead>
        <tr>
            <th>Name</th>
            <th>Brand</th>
            <th>Model</th>
            <th>Quantity</th>
        </tr>
        </thead>
        <tbody>
        <%
            boolean hasData = false;
            while (rs.next()) {
                hasData = true;
        %>
            <tr>
                <td><%= rs.getString("NAME") %></td>
                <td><%= rs.getString("BRAND") %></td>
                <td><%= rs.getString("MODEL") %></td>
                <td><%= rs.getInt("QUANTITY") %></td>
            </tr>
        <%
            }
            if (!hasData) {
        %>
            <tr>
                <td colspan="4">No items found for this receipt.</td>
            </tr>
        <%
            }
        %>
        </tbody>
    </table>
<%
        } catch (Exception e) {
            errorMessage = e.getMessage();
        } finally {
            if (rs != null) try { rs.close(); } catch(Exception ignored) {}
            if (ps != null) try { ps.close(); } catch(Exception ignored) {}
            if (conn != null) try { conn.close(); } catch(Exception ignored) {}
        }
    } else {
        notFoundMessage = "Transaction ID not provided.";
    }

    if (errorMessage != null) {
%>
    <p style="color:red;"><strong>Error:</strong> <%= errorMessage %></p>
<% } else if (notFoundMessage != null) { %>
    <p style="color:red;"><%= notFoundMessage %></p>
<% } %>

    <button class="btn-print" onclick="window.print();">Print Receipt</button>
    <button class="btn-back" onclick="window.location.href='viewreceipts.jsp'">Back to Receipts</button>
</div>
</body>
</html>
