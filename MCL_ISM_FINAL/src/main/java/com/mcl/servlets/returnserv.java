package com.mcl.servlets;

import java.io.IOException;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.Random;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.dbUtil;

@WebServlet("/returnserv")
public class returnserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String empid = request.getParameter("empid");
        String transactionId = request.getParameter("transactionId");
        String productName = request.getParameter("productName");
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        String description = request.getParameter("description");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();

            // Generate return transaction ID: "RI-" + 5-digit random number
            Random rand = new Random();
            int randomNum = 10000 + rand.nextInt(90000);
            String returnTransactionId = "RI-" + randomNum;

            // Step 1: Insert into RETURNITEMS table with the new returnTransactionId
            String returnSql = "INSERT INTO RETURNITEMS (RETURN_ID, EMPLOYEE_ID, TRANSACTION_ID, PRODUCT_NAME, BRAND, MODEL, DESCRIPTION, RETURN_DATE) " +
                               "VALUES (?, ?, ?, ?, ?, ?, ?, SYSTIMESTAMP)";
            ps = conn.prepareStatement(returnSql);
            ps.setString(1, returnTransactionId); // Use generated returnTransactionId here
            ps.setString(2, empid);
            ps.setString(3, transactionId);
            ps.setString(4, productName);
            ps.setString(5, brand);
            ps.setString(6, model);
            ps.setString(7, description);
            ps.executeUpdate();
            ps.close();

            // Step 2: Get product ID and update stock quantity
            String productId = null;
            int updatedQty = 0;

            String selectSql = "SELECT PRODUCT_ID, STOCK_QUANTITY FROM PRODUCT_STOCK WHERE PRODUCT_NAME = ? AND BRAND = ? AND MODEL = ?";
            ps = conn.prepareStatement(selectSql);
            ps.setString(1, productName);
            ps.setString(2, brand);
            ps.setString(3, model);
            rs = ps.executeQuery();

            if (rs.next()) {
                productId = rs.getString("PRODUCT_ID");
                int currentQty = rs.getInt("STOCK_QUANTITY");
                updatedQty = currentQty + 1;
            } else {
                response.sendRedirect("return.jsp?error=not_found");
                return;
            }
            rs.close();
            ps.close();

            String updateSql = "UPDATE PRODUCT_STOCK SET STOCK_QUANTITY = ? WHERE PRODUCT_ID = ?";
            ps = conn.prepareStatement(updateSql);
            ps.setInt(1, updatedQty);
            ps.setString(2, productId);
            ps.executeUpdate();
            ps.close();

            // Step 3: Insert into STOCK_AUDIT
            String auditSql = "INSERT INTO STOCK_AUDIT (AUDIT_ID, PRODUCT_ID, PRODUCT_NAME, BRAND, MODEL, QUANTITY_CHANGED, ACTION_TYPE, TIMESTAMP) " +
                              "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(auditSql);
            ps.setString(1, java.util.UUID.randomUUID().toString());
            ps.setString(2, productId);
            ps.setString(3, productName);
            ps.setString(4, brand);
            ps.setString(5, model);
            ps.setInt(6, 1); // returning 1 unit
            ps.setString(7, "RETURN");
            ps.setTimestamp(8, Timestamp.valueOf(LocalDateTime.now()));
            ps.executeUpdate();
            ps.close();

            // Step 4: Insert into STOCK_MOVEMENT_LOG
            String movementSql = "INSERT INTO STOCK_MOVEMENT_LOG " +
            	    "(ID, PRODUCT_NAME, MODEL, BRAND, QUANTITY, ACTION_TYPE, BY_EMPLOYEE_ID, DESCRIPTION, ACTION_TIMESTAMP) " +
            	    "VALUES (MOVEMENT_LOG_SEQ.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, SYSDATE)";
            ps = conn.prepareStatement(movementSql);
            ps.setString(1, productName);
            ps.setString(2, model);
            ps.setString(3, brand);
            ps.setInt(4, 1); // returned quantity
            ps.setString(5, "RETURN");
            ps.setString(6, empid);
            ps.setString(7, description);
            ps.executeUpdate();

            response.sendRedirect("return.jsp?success=true");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("return.jsp?error=true");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
