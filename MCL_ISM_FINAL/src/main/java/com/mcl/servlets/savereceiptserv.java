package com.mcl.servlets;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.dbUtil;

@WebServlet("/savereceiptserv")
public class savereceiptserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public savereceiptserv() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String transactionId = request.getParameter("transactionId");
        String source = request.getParameter("source");
        String description = request.getParameter("description");
        String receiptData = request.getParameter("receiptData"); // Format: name|brand|model|qty;...

        Connection con = null;
        PreparedStatement insertStmt = null;
        PreparedStatement updateStockStmt = null;
        PreparedStatement stockCheckStmt = null;
        ResultSet rs = null;

        try {
            if (receiptData == null || receiptData.trim().isEmpty()) {
                throw new Exception("Receipt data is empty!");
            }

            con = dbUtil.getConnection();
            con.setAutoCommit(false);

            String[] items = receiptData.split(";");
            for (String item : items) {
                String[] parts = item.split("\\|");
                if (parts.length != 4) continue;

                String name = parts[0];
                String brand = parts[1];
                String model = parts[2];
                int quantity = Integer.parseInt(parts[3]);

                // Check stock availability
                String stockSql = "SELECT STOCK_QUANTITY FROM PRODUCT_STOCK WHERE PRODUCT_NAME = ? AND BRAND = ? AND MODEL = ?";
                stockCheckStmt = con.prepareStatement(stockSql);
                stockCheckStmt.setString(1, name);
                stockCheckStmt.setString(2, brand);
                stockCheckStmt.setString(3, model);
                rs = stockCheckStmt.executeQuery();

                int availableStock = -1;
                if (rs.next()) {
                    availableStock = rs.getInt("STOCK_QUANTITY");
                } else {
                    throw new Exception("Product not found in stock: " + name + " | " + brand + " | " + model);
                }

                if (quantity > availableStock) {
                    throw new Exception("Insufficient stock for: " + name + " | Available: " + availableStock);
                }

                // Insert into ISSUEITEM table
                String insertSql = "INSERT INTO ISSUEITEM (ID, TRANSACTION_ID, CREATED_AT, SOURCE, PRODUCT_ID, NAME, BRAND, MODEL, QUANTITY, ISSUE_TIME, DESCRIPTION) "
                        + "VALUES (ISSUEITEM_SEQ.NEXTVAL, ?, SYSDATE, ?, ?, ?, ?, ?, ?, SYSTIMESTAMP, ?)";
                insertStmt = con.prepareStatement(insertSql);
                insertStmt.setString(1, transactionId);
                insertStmt.setString(2, source);
                insertStmt.setString(3, name + brand + model); // Basic product ID
                insertStmt.setString(4, name);
                insertStmt.setString(5, brand);
                insertStmt.setString(6, model);
                insertStmt.setInt(7, quantity);
                insertStmt.setString(8, description);
                insertStmt.executeUpdate();

                // Update PRODUCT_STOCK table
                String updateSql = "UPDATE PRODUCT_STOCK SET STOCK_QUANTITY = STOCK_QUANTITY - ? WHERE PRODUCT_NAME = ? AND BRAND = ? AND MODEL = ?";
                updateStockStmt = con.prepareStatement(updateSql);
                updateStockStmt.setInt(1, quantity);
                updateStockStmt.setString(2, name);
                updateStockStmt.setString(3, brand);
                updateStockStmt.setString(4, model);
                updateStockStmt.executeUpdate();

                // Close inner statements before next loop
                stockCheckStmt.close();
                updateStockStmt.close();
                insertStmt.close();
            }

            con.commit();
            response.sendRedirect("viewreceipts.jsp?success=1&id=" + transactionId);

        } catch (Exception e) {
            try {
                if (con != null) con.rollback();
            } catch (Exception rollbackEx) {
                rollbackEx.printStackTrace();
            }

            response.setContentType("text/html");
            response.getWriter().println("<h2>Error Processing Receipt</h2>");
            response.getWriter().println("<p>" + e.getMessage() + "</p>");
            response.getWriter().println("<a href='cart.jsp'>← Back to Cart</a>");

        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (stockCheckStmt != null) stockCheckStmt.close(); } catch (Exception ignored) {}
            try { if (insertStmt != null) insertStmt.close(); } catch (Exception ignored) {}
            try { if (updateStockStmt != null) updateStockStmt.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("cart.jsp");
    }
}