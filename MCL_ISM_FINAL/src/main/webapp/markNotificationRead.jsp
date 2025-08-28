import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/markNotificationRead")
public class markNotificationRead extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String notifId = request.getParameter("notifId");

        if (notifId == null || notifId.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String updateSQL = "UPDATE NOTIFICATIONS SET STATUS = 'read' WHERE NOTIF_ID = ?";

        try (Connection conn = dbUtil.getConnection();
             PreparedStatement pst = conn.prepareStatement(updateSQL)) {

            pst.setString(1, notifId);
            pst.executeUpdate();
            response.setStatus(HttpServletResponse.SC_OK);

        } catch (SQLException e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
