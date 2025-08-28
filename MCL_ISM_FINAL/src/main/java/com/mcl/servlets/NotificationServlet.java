package com.mcl.servlets;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/NotificationServlet")
public class NotificationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        JSONArray notifications = new JSONArray();

        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("empid") == null) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                out.print("{\"error\": \"User session expired.\"}");
                return;
            }

            String empId = (String) session.getAttribute("empid");

            String query = "SELECT NOTIF_ID, MESSAGE, TYPE, STATUS, TO_CHAR(TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS FORMATTED_TIME " +
                           "FROM NOTIFICATIONS " +
                           "WHERE EMPLOYEE_ID = ? AND STATUS = 'unread' ORDER BY TIMESTAMP DESC FETCH FIRST 5 ROWS ONLY";

            try (Connection conn = dbUtil.getConnection();
                 PreparedStatement pst = conn.prepareStatement(query)) {

                pst.setString(1, empId);
                try (ResultSet rs = pst.executeQuery()) {
                    while (rs.next()) {
                        JSONObject notif = new JSONObject();
                        notif.put("id", rs.getString("NOTIF_ID"));
                        notif.put("message", rs.getString("MESSAGE"));
                        notif.put("type", rs.getString("TYPE"));
                        notif.put("status", rs.getString("STATUS"));
                        notif.put("time", rs.getString("FORMATTED_TIME"));
                        notifications.put(notif);
                    }
                }
            }

            out.print(notifications.toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\": \"Server error occurred: " + e.getMessage() + "\"}");
        }
    }
}
