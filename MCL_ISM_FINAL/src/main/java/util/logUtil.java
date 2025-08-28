package util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;

public class logUtil {

    public static void logActivity(Connection con, String empId, String role, String action, String details) {
        String sql = "INSERT INTO ACTIVITY_LOGS (EMPLOYEE_ID, ACTION, DETAILS, ROLE, LOG_TIMESTAMP) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, empId);
            ps.setString(2, action);
            ps.setString(3, details);
            ps.setString(4, role);
            ps.setTimestamp(5, new Timestamp(System.currentTimeMillis())); // Optional, since default is SYSDATE
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
