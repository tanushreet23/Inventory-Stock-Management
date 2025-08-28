<%@ page import="java.sql.*" %>
<%@ page import="util.dbUtil" %>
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
    <title>Employee Data</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f2f2f2;
            padding: 20px;
            background-image: url('images/mclbglogo.jpg'); 
            background-size: cover;
        }
        h2 {
            color: white;
            text-align: center;
        }
        table {
            border-collapse: collapse;
            width: 80%;
            margin: 20px auto;
            background-color: #fff;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
        }
        th, td {
            text-align: left;
            padding: 12px 15px;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #007BFF;
            color: white;
        }
        tr:hover {
            background-color: #f1f1f1;
        }
    </style>
</head>
<body>
    <h2>Employee Records</h2>
    <table>
        <tr>
            <th>Employee ID</th>
            <th>Employee Name</th>
            <th>Department</th>
            <th>Email</th>
        </tr>
        <%
            Connection conn = null;
            PreparedStatement pst = null;
            ResultSet rs = null;

            try {
                conn = dbUtil.getConnection();
                String query = "SELECT EMPLOYEE_ID, EMPLOYEE_NAME, DEPARTMENT, EMAIL FROM STOCKMANAGEMENT";
                pst = conn.prepareStatement(query);
                rs = pst.executeQuery();

                while (rs.next()) {
        %>
        <tr>
            <td><%= rs.getString("EMPLOYEE_ID") %></td>
            <td><%= rs.getString("EMPLOYEE_NAME") %></td>
            <td><%= rs.getString("DEPARTMENT") %></td>
            <td><%= rs.getString("EMAIL") %></td>
        </tr>
        <%
                }
            } catch (Exception e) {
        %>
        <tr>
            <td colspan="4" style="color:red; text-align:center;">Error: <%= e.getMessage() %></td>
        </tr>
        <%
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception ex) {}
                try { if (pst != null) pst.close(); } catch (Exception ex) {}
                try { if (conn != null) conn.close(); } catch (Exception ex) {}
            }
        %>
    </table>
</body>
</html>
