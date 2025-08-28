package com.mcl.servlets;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/loginserv")
public class loginserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public loginserv() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String empid = request.getParameter("empid");
        String pswd = request.getParameter("pswd");

        String query = "SELECT EMPLOYEE_ID, PASSWORD, ROLE FROM STOCKMANAGEMENT WHERE EMPLOYEE_ID = ? AND PASSWORD = ?";

        try (Connection conn = dbUtil.getConnection();
             PreparedStatement pst = conn.prepareStatement(query)) {

            pst.setString(1, empid);
            pst.setString(2, pswd);

            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    String role = rs.getString("ROLE");

                    // Create session and store user info
                    HttpSession session = request.getSession();
                    session.setAttribute("empid", empid);
                    session.setAttribute("role", role);

                    // ✅ Unified dashboard for all users
                    response.sendRedirect("dashboard.jsp");

                } else {
                    // Invalid credentials
                    request.setAttribute("error", "Invalid credentials. Please try again.");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Server error: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }
}