
package com.mcl.servlets;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/fetchTransactionDetails")
public class fetchTransactionDetails extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String transactionId = request.getParameter("transactionId");

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        try (Connection conn = dbUtil.getConnection()) {
            String query = "SELECT PRODUCT_ID, NAME, BRAND, MODEL FROM ISSUEITEM WHERE TRANSACTION_ID = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, transactionId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String json = String.format(
                        "{\"productName\": \"%s\", \"brand\": \"%s\", \"model\": \"%s\"}",
                        rs.getString("NAME"), rs.getString("BRAND"), rs.getString("MODEL")
                );
                out.print(json);
            } else {
                out.print("{\"error\": \"Transaction not found\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"error\": \"Server error\"}");
        }
    }
}
