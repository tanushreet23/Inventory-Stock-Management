<%@ page import="java.sql.*, util.dbUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String transactionId = request.getParameter("transactionId");
    if (transactionId == null || transactionId.trim().isEmpty()) {
%>
    <h2 style="color:red;">Error: Missing transactionId parameter. Please go back and try again.</h2>
<%
        return;
    }

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = dbUtil.getConnection();

        ps = conn.prepareStatement("SELECT NAME, BRAND, MODEL, QUANTITY, DESCRIPTION, ISSUE_TIME FROM ISSUEITEM WHERE TRANSACTION_ID = ?");
        ps.setString(1, transactionId);
        rs = ps.executeQuery();

        if (!rs.isBeforeFirst()) { // no rows found
%>
            <h2 style="color:red;">No receipt found for transaction ID: <%= transactionId %></h2>
<%
        } else {
%>
            <h2>Receipt for Transaction ID: <%= transactionId %></h2>
            <table border="1" cellpadding="8" cellspacing="0" style="border-collapse: collapse;">
                <thead>
                    <tr>
                        <th>Product Name</th>
                        <th>Brand</th>
                        <th>Model</th>
                        <th>Quantity</th>
                        <th>Description</th>
                        <th>Issue Time</th>
                    </tr>
                </thead>
                <tbody>
<%
            while (rs.next()) {
%>
                    <tr>
                        <td><%= rs.getString("NAME") %></td>
                        <td><%= rs.getString("BRAND") %></td>
                        <td><%= rs.getString("MODEL") %></td>
                        <td><%= rs.getInt("QUANTITY") %></td>
                        <td><%= rs.getString("DESCRIPTION") %></td>
                        <td><%= rs.getTimestamp("ISSUE_TIME") %></td>
                    </tr>
<%
            }
%>
                </tbody>
            </table>
<%
        }
    } catch (Exception e) {
%>
    <h2 style="color:red;">Error loading receipt: <%= e.getMessage() %></h2>
<%
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignore) {}
        if (ps != null) try { ps.close(); } catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
