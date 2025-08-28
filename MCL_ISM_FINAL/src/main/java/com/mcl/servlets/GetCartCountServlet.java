package com.mcl.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

import util.dbUtil;

@WebServlet("/getCartCount")
public class GetCartCountServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        if (session == null || session.getAttribute("empid") == null) {
            out.write("{\"count\":0}");
            return;
        }

        String empid = (String) session.getAttribute("empid");
        int count = 0;

        try (Connection conn = dbUtil.getConnection()) {
            String sql = "SELECT COUNT(*) FROM CART WHERE ADDED_BY = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, empid);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) {
                        count = rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        out.write("{\"count\":" + count + "}");
    }
}
