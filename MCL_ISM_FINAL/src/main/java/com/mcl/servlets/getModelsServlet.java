package com.mcl.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import util.dbUtil;

@WebServlet("/getModelsServlet")
public class getModelsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 🛡️ Session check to block unauthorized AJAX calls
        String empid = (String) request.getSession().getAttribute("empid");
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        if (empid == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"error\": \"Unauthorized access\"}");
            return;
        }

        // 📦 Parameter validation
        String productName = request.getParameter("productName");
        String brand = request.getParameter("brand");

        if (productName == null || brand == null || productName.trim().isEmpty() || brand.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"error\": \"Missing or invalid parameters\"}");
            return;
        }

        List<String> models = new ArrayList<>();

        try (
            Connection con = dbUtil.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT DISTINCT MODEL FROM PRODUCT_STOCK WHERE PRODUCT_NAME = ? AND BRAND = ?")
        ) {
            ps.setString(1, productName);
            ps.setString(2, brand);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                models.add(rs.getString("MODEL"));
            }

            // 🧾 Return JSON array
            out.write("[");
            for (int i = 0; i < models.size(); i++) {
                out.write("\"" + models.get(i).replace("\"", "\\\"") + "\"");
                if (i < models.size() - 1) out.write(",");
            }
            out.write("]");

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"error\": \"Database error occurred\"}");
        }
    }
}
