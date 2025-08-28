package com.mcl.servlets;

import java.io.*;
import java.sql.*;
import java.util.UUID;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/stockquantityserv")
@MultipartConfig
public class stockquantityserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();

            // Get employee ID from session
            String empid = (String) request.getSession().getAttribute("empid");
            if (empid == null || empid.trim().isEmpty()) {
                response.sendRedirect("addstock.jsp?error=Session expired. Please login again.");
                return;
            }

            boolean isNew = request.getParameter("newProductName") != null &&
                            !request.getParameter("newProductName").trim().isEmpty();

            String productName = isNew ? request.getParameter("newProductName").trim() : request.getParameter("productName");
            String brand = isNew ? request.getParameter("newMake").trim() : request.getParameter("make");
            String model = isNew ? request.getParameter("newModel").trim() : request.getParameter("model");
            String quantityStr = request.getParameter("newStock");
            Part imagePart = isNew ? request.getPart("productImage") : null;

            if (productName == null || brand == null || model == null || quantityStr == null ||
                productName.isEmpty() || brand.isEmpty() || model.isEmpty() || quantityStr.isEmpty()) {
                response.sendRedirect("addstock.jsp?error=Missing required fields.");
                return;
            }

            int quantity = Integer.parseInt(quantityStr);
            int threshold = 5; // default threshold
            String productId = null;
            String imagePath = null;

            // Check if product already exists
            ps = conn.prepareStatement("SELECT PRODUCT_ID, STOCK_QUANTITY FROM PRODUCT_STOCK WHERE PRODUCT_NAME=? AND BRAND=? AND MODEL=?");
            ps.setString(1, productName);
            ps.setString(2, brand);
            ps.setString(3, model);
            rs = ps.executeQuery();

            if (rs.next()) {
                // Existing product: update stock quantity
                int currentQty = rs.getInt("STOCK_QUANTITY");
                int newQty = currentQty + quantity;
                productId = rs.getString("PRODUCT_ID");

                ps = conn.prepareStatement("UPDATE PRODUCT_STOCK SET STOCK_QUANTITY=? WHERE PRODUCT_NAME=? AND BRAND=? AND MODEL=?");
                ps.setInt(1, newQty);
                ps.setString(2, productName);
                ps.setString(3, brand);
                ps.setString(4, model);
                ps.executeUpdate();
            } else {
                // New product: generate new ID and insert
                productId = UUID.randomUUID().toString();

                if (imagePart != null && imagePart.getSize() > 0) {
                    String fileName = UUID.randomUUID().toString() + "_" + imagePart.getSubmittedFileName();
                    String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads";
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) uploadDir.mkdirs();

                    imagePath = "uploads/" + fileName;
                    File file = new File(uploadDir, fileName);
                    try (InputStream input = imagePart.getInputStream();
                         FileOutputStream output = new FileOutputStream(file)) {
                        byte[] buffer = new byte[1024];
                        int bytesRead;
                        while ((bytesRead = input.read(buffer)) != -1) {
                            output.write(buffer, 0, bytesRead);
                        }
                    }
                }

                ps = conn.prepareStatement(
                        "INSERT INTO PRODUCT_STOCK (PRODUCT_ID, PRODUCT_NAME, MODEL, BRAND, STOCK_QUANTITY, IMAGE_PATH, THRESHOLD) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?)");
                ps.setString(1, productId);
                ps.setString(2, productName);
                ps.setString(3, model);
                ps.setString(4, brand);
                ps.setInt(5, quantity);
                ps.setString(6, imagePath);
                ps.setInt(7, threshold);
                ps.executeUpdate();
            }

            // Log into STOCK_AUDIT
            String auditId = UUID.randomUUID().toString();
            ps = conn.prepareStatement(
                    "INSERT INTO STOCK_AUDIT (AUDIT_ID, PRODUCT_ID, PRODUCT_NAME, BRAND, MODEL, QUANTITY_CHANGED, ACTION_TYPE, TIMESTAMP) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
            ps.setString(1, auditId);
            ps.setString(2, productId);
            ps.setString(3, productName);
            ps.setString(4, brand);
            ps.setString(5, model);
            ps.setInt(6, quantity);
            ps.setString(7, "ADD");
            ps.setTimestamp(8, new java.sql.Timestamp(System.currentTimeMillis()));
            ps.executeUpdate();

            // Log into STOCK_MOVEMENT_LOG
            ps = conn.prepareStatement(
                    "INSERT INTO STOCK_MOVEMENT_LOG (ID, PRODUCT_NAME, MODEL, BRAND, QUANTITY, ACTION_TYPE, BY_EMPLOYEE_ID, DESCRIPTION, ACTION_TIMESTAMP) " +
                    "VALUES (MOVEMENT_LOG_SEQ.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, SYSDATE)");
            ps.setString(1, productName);
            ps.setString(2, model);
            ps.setString(3, brand);
            ps.setInt(4, quantity);
            ps.setString(5, "ADD");
            ps.setString(6, empid);
            ps.setString(7, "Stock added to inventory");
            ps.executeUpdate();

            response.sendRedirect("addstock.jsp?success=Stock updated successfully!");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("addstock.jsp?error=An error occurred while updating stock.");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
