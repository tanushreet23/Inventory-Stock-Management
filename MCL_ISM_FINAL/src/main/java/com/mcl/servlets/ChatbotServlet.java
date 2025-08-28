package com.mcl.servlets;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import util.dbUtil;

@WebServlet("/chatbot")
public class ChatbotServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userMessage = request.getParameter("message");
        if (userMessage == null || userMessage.trim().isEmpty()) {
            sendJsonResponse(response, "Please enter a message.");
            return;
        }

        userMessage = userMessage.toLowerCase();

        String reply;

        try {
            if (userMessage.contains("stock")) {
                // Extract product name (basic example)
                String product = extractProductName(userMessage);
                int stockQty = getStockQuantity(product);
                if (stockQty >= 0) {
                    reply = "Current stock of " + product + " is " + stockQty + " units.";
                } else {
                    reply = "Sorry, I couldn't find stock information for '" + product + "'.";
                }
            } else if (userMessage.contains("issued")) {
                // Extract product name if possible
                String product = extractProductName(userMessage);
                int issuedQty = getIssuedQuantity(product);
                if (issuedQty >= 0) {
                    reply = "Total issued quantity of " + product + " is " + issuedQty + " units.";
                } else {
                    reply = "Sorry, no issued items found for '" + product + "'.";
                }
            } else if (userMessage.contains("return") || userMessage.contains("returned")) {
                int returnQty = getReturnQuantity();
                reply = "There are " + returnQty + " items pending for return.";
            } else {
                reply = "Sorry, I didn't understand that. Try asking about stock, issued items, or returns.";
            }
        } catch (Exception e) {
            e.printStackTrace();
            reply = "Sorry, an error occurred while fetching the information.";
        }

        sendJsonResponse(response, reply);
    }

    private void sendJsonResponse(HttpServletResponse response, String message) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        String json = "{\"reply\":\"" + message.replace("\"", "\\\"") + "\"}";
        response.getWriter().write(json);
    }

    // Basic product name extraction (improve this as needed)
    private String extractProductName(String message) {
        // Simple check for known product keywords
        if (message.contains("printer")) return "printer";
        if (message.contains("monitor")) return "monitor";
        if (message.contains("keyboard")) return "keyboard";
        if (message.contains("mouse")) return "mouse";
        // Default fallback
        return "all products";
    }

    // Query stock quantity from PRODUCTS table
    private int getStockQuantity(String product) throws Exception {
        String sql;
        if ("all products".equals(product)) {
            sql = "SELECT SUM(quantity) FROM PRODUCTS";
        } else {
            sql = "SELECT SUM(quantity) FROM PRODUCTS WHERE LOWER(product_name) LIKE ?";
        }
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (!"all products".equals(product)) {
                ps.setString(1, "%" + product + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return -1;
    }

    // Query issued quantity from ISSUEITEM table
    private int getIssuedQuantity(String product) throws Exception {
        String sql;
        if ("all products".equals(product)) {
            sql = "SELECT SUM(quantity) FROM ISSUEITEM";
        } else {
            sql = "SELECT SUM(quantity) FROM ISSUEITEM WHERE LOWER(name) LIKE ?";
        }
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (!"all products".equals(product)) {
                ps.setString(1, "%" + product + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return -1;
    }

    // Query return quantity (you may need to adjust based on your return table)
    private int getReturnQuantity() throws SQLException {
        // Example: counting items pending return from RETURNITEM or similar table
        String sql = "SELECT COUNT(*) FROM RETURNITEM WHERE status = 'pending'";
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
        return 0;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/plain");
        response.getWriter().write("Chatbot servlet is reachable");
    }
}
