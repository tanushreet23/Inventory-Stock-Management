<%@ page import="java.sql.*, util.dbUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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

    String selectedAction = request.getParameter("actionType");
    if (selectedAction == null) selectedAction = "all";
    String search = request.getParameter("search");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Stock Movement Log</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f9fcff;
            padding: 20px;
        }

        h2 {
            text-align: center;
            margin-bottom: 20px;
            color: #2c3e50;
        }

        .filter-bar {
            text-align: center;
            margin-bottom: 20px;
        }

        .filter-bar form {
            display: inline-block;
        }

        select, input[type="text"], button {
            padding: 8px 10px;
            margin-right: 10px;
            font-size: 14px;
            border: 1px solid #ccc;
            border-radius: 5px;
        }

        button {
            background-color: #2c557f;
            color: white;
            cursor: pointer;
        }

        button:hover {
            background-color: #1e3d5d;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 5px;
            overflow: hidden;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }

        th, td {
            padding: 10px 12px;
            border-bottom: 1px solid #eee;
            text-align: left;
        }

        th {
            background-color: #2c557f;
            color: white;
        }

        tr:hover {
            background-color: #f1f7ff;
        }

        .no-records {
            text-align: center;
            color: #999;
            margin-top: 20px;
        }
    </style>
</head>
<body>

<h2>Stock Movement Log</h2>

<div class="filter-bar">
    <form method="get">
        <select name="actionType" onchange="this.form.submit()">
            <option value="all" <%= "all".equals(selectedAction) ? "selected" : "" %>>All</option>
            <option value="add" <%= "add".equalsIgnoreCase(selectedAction) ? "selected" : "" %>>Add</option>
            <option value="issue" <%= "issue".equalsIgnoreCase(selectedAction) ? "selected" : "" %>>Issue</option>
            <option value="return" <%= "return".equalsIgnoreCase(selectedAction) ? "selected" : "" %>>Return</option>
        </select>

        <input type="text" name="search" placeholder="Search Product / Emp ID" value="<%= search != null ? search : "" %>"/>
        <button type="submit">Search</button>
        <button type="button" onclick="window.location='stockmovementlog.jsp'">Reset</button>
    </form>
</div>

<table>
    <tr>
        <th>ID</th>
        <th>Product</th>
        <th>Brand</th>
        <th>Model</th>
        <th>Quantity</th>
        <th>Action</th>
        <th>Employee ID</th>
        <th>Description</th>
        <th>Timestamp</th>
    </tr>

    <%
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();
            String query = "SELECT * FROM STOCK_MOVEMENT_LOG WHERE 1=1";

            if (!"all".equalsIgnoreCase(selectedAction)) {
                query += " AND LOWER(ACTION_TYPE) = ?";
            }
            if (search != null && !search.trim().isEmpty()) {
                query += " AND (LOWER(PRODUCT_NAME) LIKE ? OR LOWER(BY_EMPLOYEE_ID) LIKE ?)";
            }

            query += " ORDER BY ACTION_TIMESTAMP DESC";

            ps = conn.prepareStatement(query);

            int i = 1;
            if (!"all".equalsIgnoreCase(selectedAction)) {
                ps.setString(i++, selectedAction.toLowerCase());
            }
            if (search != null && !search.trim().isEmpty()) {
                ps.setString(i++, "%" + search.toLowerCase() + "%");
                ps.setString(i++, "%" + search.toLowerCase() + "%");
            }

            rs = ps.executeQuery();

            boolean hasData = false;
            while (rs.next()) {
                hasData = true;
    %>
    <tr>
        <td><%= rs.getInt("ID") %></td>
        <td><%= rs.getString("PRODUCT_NAME") %></td>
        <td><%= rs.getString("BRAND") %></td>
        <td><%= rs.getString("MODEL") %></td>
        <td><%= rs.getInt("QUANTITY") %></td>
        <td><%= rs.getString("ACTION_TYPE") %></td>
        <td><%= rs.getString("BY_EMPLOYEE_ID") %></td>
        <td><%= rs.getString("DESCRIPTION") %></td>
        <td><%= rs.getTimestamp("ACTION_TIMESTAMP") %></td>
    </tr>
    <%
            }

            if (!hasData) {
    %>
        <tr><td colspan="9" class="no-records">No stock movement records found.</td></tr>
    <%
            }

        } catch (Exception e) {
            out.println("<tr><td colspan='9' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception ignored) {}
            if (ps != null) try { ps.close(); } catch (Exception ignored) {}
            if (conn != null) try { conn.close(); } catch (Exception ignored) {}
        }
    %>
</table>

</body>
</html>
