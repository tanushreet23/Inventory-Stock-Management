package com.mcl.servlets;

import java.io.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;
import util.dbUtil;

@WebServlet("/checkStockServlet")
public class checkStockServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String pname = request.getParameter("name");
        String model = request.getParameter("model");
        String brand = request.getParameter("brand");

        response.setContentType("text/plain");

        try (Connection conn = dbUtil.getConnection()) {
            PreparedStatement ps = conn.prepareStatement(
                "SELECT STOCK_QUANTITY FROM PRODUCT_STOCK WHERE PRODUCT_NAME = ? AND MODEL = ? AND BRAND = ?");
            ps.setString(1, pname);
            ps.setString(2, model);
            ps.setString(3, brand);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int stock = rs.getInt("STOCK_QUANTITY");
                response.getWriter().print(stock);
            } else {
                response.getWriter().print("0");
            }

            rs.close();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().print("error");
        }
    }
}
