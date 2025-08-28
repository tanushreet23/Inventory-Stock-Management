package com.mcl.servlets;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/MarkAllReadServlet")
public class MarkAllReadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empid") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String empid = (String) session.getAttribute("empid");

        try (Connection conn = dbUtil.getConnection()) {
            String query = "UPDATE NOTIFICATIONS SET STATUS = 'read' WHERE EMPLOYEE_ID = ? AND STATUS = 'unread'";
            try (PreparedStatement pst = conn.prepareStatement(query)) {
                pst.setString(1, empid);
                pst.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("view_notifications.jsp");
    }
}
