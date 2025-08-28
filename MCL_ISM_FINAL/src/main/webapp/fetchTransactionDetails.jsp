<%@ page import="java.sql.*, org.json.JSONObject, util.dbUtil" %>
<%@ page contentType="application/json;charset=UTF-8" %>
<%
    String transactionId = request.getParameter("transactionId");
    JSONObject json = new JSONObject();

    try (Connection conn = dbUtil.getConnection()) {
        String sql = "SELECT NAME, BRAND, MODEL FROM ISSUEITEM WHERE TRANSACTION_ID = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, transactionId);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            json.put("success", true);
            json.put("productName", rs.getString("NAME"));
            json.put("brand", rs.getString("BRAND"));
            json.put("model", rs.getString("MODEL"));
        } else {
            json.put("success", false);
        }
    } catch (Exception e) {
        json.put("success", false);
    }

    out.print(json.toString());
%>
