package com.mcl.servlets;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/UpdateReturnStatusServlet")
public class UpdateReturnStatusServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String returnId = request.getParameter("returnId");
        String status = request.getParameter("status");

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = dbUtil.getConnection();
            String sql = "UPDATE RETURNITEMS SET STATUS = ? WHERE RETURN_ID = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, returnId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
