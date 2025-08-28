<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role))) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
%>


<%@ page import="java.sql.*, util.dbUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Low Stock Alert</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 20px;
            background-image: url('images/mclbglogo.jpg');
        }

        h2 {
            color: white;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            background: #fff;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }

        th, td {
            padding: 12px 15px;
            text-align: center;
            border-bottom: 1px solid #ddd;
        }

        th {
            background-color: #2980b9;
            color: white;
        }

        tr:hover {
            background-color: #f1f1f1;
        }

        .low {
            color: red;
            font-weight: bold;
        }

        .restock-btn {
            background-color: #2980b9;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 13px;
        }

        .restock-btn:hover {
            background-color: #1f618d;
        }
    </style>
</head>
<body>
<h2 style="text-align: center; color: crimson; margin-top: 20px;">⚠️ Low Stock Products</h2>

    <%
        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;
        try {
            conn = dbUtil.getConnection();
            String sql = "SELECT * FROM PRODUCT_STOCK WHERE STOCK_QUANTITY < 5"; // adjust threshold
            pst = conn.prepareStatement(sql);
            rs = pst.executeQuery();
    %>

    <table>
        <tr>
            <th>Product ID</th>
            <th>Name</th>
            <th>Model</th>
            <th>Brand</th>
            <th>Stock Qty</th>
            <th>Status</th>
            <th>Action</th>
        </tr>

        <%
            while (rs.next()) {
                String productId = rs.getString("PRODUCT_ID");
        %>
        <tr>
            <td><%= productId %></td>
            <td><%= rs.getString("PRODUCT_NAME") %></td>
            <td><%= rs.getString("MODEL") %></td>
            <td><%= rs.getString("BRAND") %></td>
            <td><%= rs.getInt("STOCK_QUANTITY") %></td>
            <td class="low">LOW STOCK</td>
            <td>
                <form action="addstock.jsp" method="get" style="margin: 0;">
                    <input type="hidden" name="productId" value="<%= productId %>" />
                    <input type="submit" value="Restock" class="restock-btn" />
                </form>
            </td>
        </tr>
        <%
            }
        %>
    </table>

    <%
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pst != null) pst.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    %>
</body>
</html>
