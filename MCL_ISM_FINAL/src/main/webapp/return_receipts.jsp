<%@ page import="java.sql.*, java.util.*, util.dbUtil" %>
<%@ page session="true" contentType="text/html;charset=UTF-8" language="java" %>
<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");
    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>
<html>
<head>
    <title>Return Receipts</title>
    <style>
        body { font-family: Arial; background: #f0f2f5; margin: 20px; }
        table { width: 100%; border-collapse: collapse; background: #fff; }
        th, td { padding: 12px; border: 1px solid #ccc; text-align: center; }
        th { background-color: #e0e0e0; }
        .btn { padding: 6px 10px; cursor: pointer; border: none; border-radius: 5px; }
        .approve { background-color: #4CAF50; color: white; }
        .reject { background-color: #f44336; color: white; }
        .pending { color: orange; font-weight: bold; }
        .approved { color: green; font-weight: bold; }
        .rejected { color: red; font-weight: bold; }
    </style>
    <script>
        function updateStatus(returnId, status) {
            const xhr = new XMLHttpRequest();
            xhr.open("POST", "UpdateReturnStatusServlet", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    alert("Status updated successfully!");
                    location.reload();
                }
            };
            xhr.send("returnId=" + returnId + "&status=" + status);
        }
    </script>
</head>
<body>
    <h2>Returned Items</h2>
    <table>
        <tr>
            <th>Return ID</th>
            <th>Employee ID</th>
            <th>Transaction ID</th>
            <th>Product</th>
            <th>Brand</th>
            <th>Model</th>
            <th>Description</th>
            <th>Return Date</th>
            <th>Status</th>
            <% if ("admin".equals(role)) { %><th>Actions</th><% } %>
        </tr>
<%
    try {
        conn = dbUtil.getConnection();
        String query = "SELECT * FROM RETURNITEMS";
        if (!"admin".equals(role)) {
            query += " WHERE EMPLOYEE_ID = ?";
        }
        ps = conn.prepareStatement(query);
        if (!"admin".equals(role)) {
            ps.setString(1, empid);
        }
        rs = ps.executeQuery();

        while (rs.next()) {
            String status = rs.getString("STATUS");
%>
        <tr>
            <td><%= rs.getString("RETURN_ID") %></td>
            <td><%= rs.getString("EMPLOYEE_ID") %></td>
            <td><%= rs.getString("TRANSACTION_ID") %></td>
            <td><%= rs.getString("PRODUCT_NAME") %></td>
            <td><%= rs.getString("BRAND") %></td>
            <td><%= rs.getString("MODEL") %></td>
            <td><%= rs.getString("DESCRIPTION") %></td>
            <td><%= rs.getTimestamp("RETURN_DATE") %></td>
            <td class="<%= status.toLowerCase() %>"><%= status %></td>
            <% if ("admin".equals(role)) { %>
                <td>
                    <% if ("Pending".equalsIgnoreCase(status)) { %>
                        <button class="btn approve" onclick="updateStatus('<%= rs.getString("RETURN_ID") %>', 'Approved')">Approve</button>
                        <button class="btn reject" onclick="updateStatus('<%= rs.getString("RETURN_ID") %>', 'Rejected')">Reject</button>
                    <% } else { %>
                        -
                    <% } %>
                </td>
            <% } %>
        </tr>
<%
        }
    } catch (Exception e) {
        e.printStackTrace();
%>
    <tr><td colspan="10">Error loading data.</td></tr>
<%
    } 
%>
    </table>
</body>
</html>
