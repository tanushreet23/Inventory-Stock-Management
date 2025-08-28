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
<%@ page import="java.sql.*, java.util.*, util.dbUtil" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>All Notifications</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f7f9fc;
            margin: 0;
            padding: 20px;
            background-image: url('images/mclbglogo.jpg');
        }

        h2 {
            text-align: center;
            color: white;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
            margin-top: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }

        th, td {
            padding: 12px 16px;
            border-bottom: 1px solid #ddd;
            text-align: left;
        }

        th {
            background-color: #2c557f;
            color: white;
        }

        tr:hover {
            background-color: #f1f1f1;
        }

        .status-unread {
            color: red;
            font-weight: bold;
        }

        .status-read {
            color: green;
        }
    </style>
</head>
<body>

<h2>ALL NOTIFICATIONS</h2>

<table>
    <thead>
        <tr>
            <th>#</th>
            <th>Message</th>
            <th>Type</th>
            <th>Status</th>
            <th>Timestamp</th>
        </tr>
    </thead>
    <tbody>
        <%
            int count = 1;
            try (Connection conn = dbUtil.getConnection()) {
                String query;

                if ("admin".equalsIgnoreCase(role)) {
                    query = "SELECT * FROM NOTIFICATIONS ORDER BY TIMESTAMP DESC";
                } else {
                    query = "SELECT * FROM NOTIFICATIONS WHERE EMPLOYEE_ID = ? ORDER BY TIMESTAMP DESC";
                }

                try (PreparedStatement pst = conn.prepareStatement(query)) {
                    if (!"admin".equalsIgnoreCase(role)) {
                        pst.setString(1, empid);
                    }

                    try (ResultSet rs = pst.executeQuery()) {
                        while (rs.next()) {
                            String message = rs.getString("MESSAGE");
                            String type = rs.getString("TYPE");
                            String status = rs.getString("STATUS");
                            Timestamp ts = rs.getTimestamp("TIMESTAMP");
        %>
        <tr>
            <td><%= count++ %></td>
            <td><%= message %></td>
            <td><%= type %></td>
            <td class="<%= "unread".equalsIgnoreCase(status) ? "status-unread" : "status-read" %>">
                <%= status %>
            </td>
            <td><%= ts %></td>
        </tr>
        <%
                        }
                    }
                }
            } catch (Exception e) {
                out.println("<tr><td colspan='5'>Error loading notifications: " + e.getMessage() + "</td></tr>");
                e.printStackTrace();
            }
        %>
    </tbody>
</table>

</body>
</html>
