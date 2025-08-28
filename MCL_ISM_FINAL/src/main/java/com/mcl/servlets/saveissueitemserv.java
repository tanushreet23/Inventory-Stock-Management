package com.mcl.servlets;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.Random;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/saveissueitemserv")
public class saveissueitemserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Generate transaction ID starting with IS- + 5 digit random number
        Random random = new Random();
        String transactionId = String.format("IS-%05d", random.nextInt(100000));

        // Retrieve parameters from form
        String productId = request.getParameter("productId");
        String name = request.getParameter("productName");
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        String source = request.getParameter("source");
        String description = request.getParameter("description");
        String empid = (String) request.getSession().getAttribute("empid"); // Employee issuing item

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        // Parse quantity safely
        int quantity;
        try {
            quantity = Integer.parseInt(request.getParameter("quantity"));
        } catch (NumberFormatException e) {
            out.println("Invalid quantity.");
            return;
        }

        // Basic validation
        if (productId == null || productId.trim().isEmpty()) {
            out.println("Error: Product ID is missing. Please go back and select a product.");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. Check current stock availability
            ps = conn.prepareStatement("SELECT STOCK_QUANTITY FROM PRODUCT_STOCK WHERE PRODUCT_ID = ?");
            ps.setString(1, productId);
            rs = ps.executeQuery();

            int currentStock = 0;
            if (rs.next()) {
                currentStock = rs.getInt("STOCK_QUANTITY");
            } else {
                conn.rollback();
                out.println("Error: Product not found.");
                return;
            }
            rs.close();
            ps.close();

            if (currentStock < quantity) {
                conn.rollback();
                out.println("Error: Insufficient stock. Current stock is " + currentStock);
                return;
            }

            // 2. Deduct quantity from stock
            ps = conn.prepareStatement("UPDATE PRODUCT_STOCK SET STOCK_QUANTITY = STOCK_QUANTITY - ? WHERE PRODUCT_ID = ?");
            ps.setInt(1, quantity);
            ps.setString(2, productId);
            int updatedRows = ps.executeUpdate();
            ps.close();

            if (updatedRows == 0) {
                conn.rollback();
                out.println("Error: Stock update failed.");
                return;
            }

            // 3. Get next ISSUEITEM ID from sequence
            int newId = 0;
            ps = conn.prepareStatement("SELECT ISSUEITEM_SEQ.NEXTVAL FROM DUAL");
            rs = ps.executeQuery();
            if (rs.next()) {
                newId = rs.getInt(1);
            }
            rs.close();
            ps.close();

            // 4. Insert issue record into ISSUEITEM table
            ps = conn.prepareStatement(
                    "INSERT INTO ISSUEITEM (ID, TRANSACTION_ID, SOURCE, PRODUCT_ID, NAME, BRAND, MODEL, QUANTITY, DESCRIPTION) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            ps.setInt(1, newId);
            ps.setString(2, transactionId);
            ps.setString(3, source);
            ps.setString(4, productId);
            ps.setString(5, name);
            ps.setString(6, brand);
            ps.setString(7, model);
            ps.setInt(8, quantity);
            ps.setString(9, description);
            ps.executeUpdate();
            ps.close();

            // 5. Insert audit record
            ps = conn.prepareStatement(
                    "INSERT INTO STOCK_AUDIT (AUDIT_ID, PRODUCT_ID, PRODUCT_NAME, BRAND, MODEL, QUANTITY_CHANGED, ACTION_TYPE, TIMESTAMP) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
            ps.setString(1, java.util.UUID.randomUUID().toString());
            ps.setString(2, productId);
            ps.setString(3, name);
            ps.setString(4, brand);
            ps.setString(5, model);
            ps.setInt(6, quantity);
            ps.setString(7, "ISSUE");
            ps.setTimestamp(8, Timestamp.valueOf(LocalDateTime.now()));
            ps.executeUpdate();
            ps.close();

            // 6. Get next STOCK_MOVEMENT_LOG ID from sequence
            int movementId = 0;
            ps = conn.prepareStatement("SELECT STOCK_MOV_LOG_SEQ.NEXTVAL FROM DUAL");
            rs = ps.executeQuery();
            if (rs.next()) {
                movementId = rs.getInt(1);
            }
            rs.close();
            ps.close();

            // 7. Insert into STOCK_MOVEMENT_LOG
            ps = conn.prepareStatement(
                    "INSERT INTO STOCK_MOVEMENT_LOG (ID, PRODUCT_NAME, MODEL, BRAND, QUANTITY, ACTION_TYPE, BY_EMPLOYEE_ID, DESCRIPTION, ACTION_TIMESTAMP) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            ps.setInt(1, movementId);
            ps.setString(2, name);
            ps.setString(3, model);
            ps.setString(4, brand);
            ps.setInt(5, quantity);
            ps.setString(6, "ISSUE");
            ps.setString(7, empid);
            ps.setString(8, description);
            ps.setTimestamp(9, Timestamp.valueOf(LocalDateTime.now()));
            ps.executeUpdate();
            ps.close();

            // Commit transaction only if all steps succeed
            conn.commit();

            // Redirect to viewreceipts.jsp with success toast
            response.sendRedirect("viewreceipts.jsp?issued=success");

        } catch (Exception e) {
            // Rollback on error and print stack trace
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            out.println("<h3>Error issuing item:</h3>");
            out.println("<pre>" + e.toString() + "</pre>");
        } finally {
            // Clean up resources
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
