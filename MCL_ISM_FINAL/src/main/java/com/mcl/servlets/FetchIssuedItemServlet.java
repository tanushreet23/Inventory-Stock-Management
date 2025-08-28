package com.mcl.servlets;
import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.sql.*;
import org.json.JSONObject;
import util.dbUtil;

@WebServlet("/FetchIssuedItemServlet")
public class FetchIssuedItemServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String txnId = request.getParameter("txnId");
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();
            String sql = "SELECT PRODUCT_NAME, BRAND, MODEL FROM ISSUEITEM WHERE RECEIPT_ID = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, txnId);
            rs = ps.executeQuery();

            JSONObject json = new JSONObject();
            if (rs.next()) {
                json.put("status", "success");
                json.put("productName", rs.getString("PRODUCT_NAME"));
                json.put("brand", rs.getString("BRAND"));
                json.put("model", rs.getString("MODEL"));
            } else {
                json.put("status", "fail");
            }

            out.print(json.toString());
        } catch (Exception e) {
            e.printStackTrace();
        } 
    }
}
