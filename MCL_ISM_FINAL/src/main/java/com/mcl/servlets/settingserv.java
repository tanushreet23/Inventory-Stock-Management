package com.mcl.servlets;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.dbUtil;

@WebServlet("/settingserv")
public class settingserv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public settingserv() {
        super();
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String empId = request.getParameter("empId");
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String newName = request.getParameter("newName");
        String newDepartment = request.getParameter("newDepartment");
        String newEmail = request.getParameter("newEmail");
        String action = request.getParameter("action");

        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;

        try {
            conn = dbUtil.getConnection();

            // Validate current credentials
            String validateQuery = "SELECT 1 FROM STOCKMANAGEMENT WHERE TRIM(EMPID) = TRIM(?) AND TRIM(PASSWORD) = TRIM(?)";
            stmt = conn.prepareStatement(validateQuery);
            stmt.setString(1, empId);
            stmt.setString(2, currentPassword);
            rs = stmt.executeQuery();

            if (!rs.next()) {
                showAlert(response, "Invalid Employee ID or Password.", "settings.jsp");
                return;
            }

            rs.close();
            stmt.close();

            if ("Delete Account".equals(action)) {
                String deleteQuery = "DELETE FROM STOCKMANAGEMENT WHERE EMPID = ?";
                stmt = conn.prepareStatement(deleteQuery);
                stmt.setString(1, empId);
                stmt.executeUpdate();
                stmt.close();

                showAlert(response, "Account deleted successfully.", "settings.jsp");
                return;
            }

            if (!"Update Settings".equals(action)) {
                showAlert(response, "Invalid action.", "settings.jsp");
                return;
            }

            StringBuilder queryBuilder = new StringBuilder("UPDATE STOCKMANAGEMENT SET ");
            boolean hasUpdate = false;

            if (newPassword != null && !newPassword.trim().isEmpty()) {
                queryBuilder.append("PASSWORD = ?, ");
                hasUpdate = true;
            }
            if (newName != null && !newName.trim().isEmpty()) {
                queryBuilder.append("EMPNAME = ?, ");
                hasUpdate = true;
            }
            if (newDepartment != null && !newDepartment.trim().isEmpty()) {
                queryBuilder.append("DEPT = ?, ");
                hasUpdate = true;
            }
            if (newEmail != null && !newEmail.trim().isEmpty()) {
                queryBuilder.append("EMAIL = ?, ");
                hasUpdate = true;
            }

            if (!hasUpdate) {
                showAlert(response, "No fields provided for update.", "settings.jsp");
                return;
            }

            // Remove trailing comma and space
            queryBuilder.setLength(queryBuilder.length() - 2);
            queryBuilder.append(" WHERE EMPID = ?");

            stmt = conn.prepareStatement(queryBuilder.toString());
            int index = 1;

            if (newPassword != null && !newPassword.trim().isEmpty())
                stmt.setString(index++, newPassword.trim());
            if (newName != null && !newName.trim().isEmpty())
                stmt.setString(index++, newName.trim());
            if (newDepartment != null && !newDepartment.trim().isEmpty())
                stmt.setString(index++, newDepartment.trim());
            if (newEmail != null && !newEmail.trim().isEmpty())
                stmt.setString(index++, newEmail.trim());

            stmt.setString(index, empId.trim());
            stmt.executeUpdate();
            stmt.close();

            showAlert(response, "Profile updated successfully.", "settings.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            showAlert(response, "An internal error occurred. Please try again later.", "settings.jsp");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            out.close();
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    public String getServletInfo() {
        return "Servlet to update or delete user settings";
    }

    private void showAlert(HttpServletResponse response, String message, String redirectPage) throws IOException {
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<script type=\"text/javascript\">");
        out.println("alert('" + message.replace("'", "\\'") + "');");
        out.println("location='" + redirectPage + "';");
        out.println("</script>");
        out.close();
    }
}
