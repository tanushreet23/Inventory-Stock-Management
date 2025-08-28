package com.mcl.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import util.dbUtil;

@WebServlet("/getBrandsServlet")
public class getBrandsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        // Authorization check
        String empid = (String) request.getSession().getAttribute("empid");
        if (empid == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"error\": \"Unauthorized\"}");
            return;
        }

        String productName = request.getParameter("productName");
        if (productName == null || productName.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"error\": \"Missing or invalid productName parameter\"}");
            return;
        }

        try (
            Connection con = dbUtil.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT DISTINCT BRAND FROM PRODUCT_STOCK WHERE PRODUCT_NAME = ?")
        ) {
            ps.setString(1, productName);
            ResultSet rs = ps.executeQuery();

            List<String> brands = new ArrayList<>();
            while (rs.next()) {
                brands.add(rs.getString("BRAND"));
            }

            // Output JSON array manually
            out.write("[");
            for (int i = 0; i < brands.size(); i++) {
                out.write("\"" + brands.get(i).replace("\"", "\\\"") + "\"");
                if (i < brands.size() - 1) out.write(",");
            }
            out.write("]");

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"error\": \"Internal Server Error\"}");
        }
    }
}
