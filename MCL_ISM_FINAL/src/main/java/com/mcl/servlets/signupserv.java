package com.mcl.servlets;
import util.dbUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/signupserv")
public class signupserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public signupserv() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String empname = request.getParameter("empname");
        String empid = request.getParameter("empid");
        String dept = request.getParameter("dept");
        String email = request.getParameter("email");
        String pswd = request.getParameter("pswd");
        String role = request.getParameter("role"); // new field

        // Validation
        if (empname == null || empid == null || dept == null || email == null || pswd == null || role == null ||
            empname.trim().isEmpty() || empid.trim().isEmpty() || dept.trim().isEmpty() ||
            email.trim().isEmpty() || pswd.trim().isEmpty() || role.trim().isEmpty()) {

            request.setAttribute("error", "All fields are required.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        if (!email.matches("^[\\w.-]+@[\\w.-]+\\.\\w+$")) {
            request.setAttribute("error", "Invalid email format.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        if (pswd.length() < 6) {
            request.setAttribute("error", "Password must be at least 6 characters long.");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement insertStmt = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();

            // Check if EMPLOYEE_ID already exists
            String checkQuery = "SELECT EMPLOYEE_ID FROM STOCKMANAGEMENT WHERE EMPLOYEE_ID = ?";
            checkStmt = conn.prepareStatement(checkQuery);
            checkStmt.setString(1, empid);
            rs = checkStmt.executeQuery();

            if (rs.next()) {
                request.setAttribute("error", "Employee ID already exists. Please choose another.");
                request.getRequestDispatcher("signup.jsp").forward(request, response);
                return;
            }

            rs.close();
            checkStmt.close();

            // Insert user into STOCKMANAGEMENT table
            String insertQuery = "INSERT INTO STOCKMANAGEMENT (EMPLOYEE_NAME, EMPLOYEE_ID, DEPARTMENT, EMAIL, PASSWORD, ROLE) VALUES (?, ?, ?, ?, ?, ?)";
            insertStmt = conn.prepareStatement(insertQuery);
            insertStmt.setString(1, empname);
            insertStmt.setString(2, empid);
            insertStmt.setString(3, dept);
            insertStmt.setString(4, email);
            insertStmt.setString(5, pswd);  // NOTE: You may hash this before storing in production
            insertStmt.setString(6, role);

            int rowsInserted = insertStmt.executeUpdate();

            if (rowsInserted > 0) {
                request.setAttribute("message", "User registered successfully!");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "User registration failed.");
                request.getRequestDispatcher("signup.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
            request.getRequestDispatcher("signup.jsp").forward(request, response);
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (checkStmt != null) checkStmt.close(); } catch (Exception ignored) {}
            try { if (insertStmt != null) insertStmt.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("signup.jsp");
    }

    public String getServletInfo() {
        return "Handles user signup with role support and validation";
    }
}