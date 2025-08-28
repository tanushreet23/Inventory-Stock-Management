package util;

import java.sql.*;

public class AnalyticsHelper {

    public static int getTotalStock() {
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT SUM(STOCK_QUANTITY) FROM PRODUCT_STOCK");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static int getTotalIssued() {
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT SUM(QUANTITY_CHANGED) FROM STOCK_AUDIT WHERE ACTION_TYPE = 'ISSUE'");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static int getTotalReturned() {
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT SUM(QUANTITY_CHANGED) FROM STOCK_AUDIT WHERE ACTION_TYPE = 'RETURN'");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static int getLowStockCount() {
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM PRODUCT_STOCK WHERE STOCK_QUANTITY <= THRESHOLD");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static String getRecentStockLogs() {
        StringBuilder sb = new StringBuilder();
        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM (SELECT * FROM STOCK_MOVEMENT_LOG ORDER BY ACTION_TIMESTAMP DESC) WHERE ROWNUM <= 10");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                sb.append("<tr>");
                sb.append("<td>").append(rs.getTimestamp("ACTION_TIMESTAMP")).append("</td>");
                sb.append("<td>").append(rs.getString("PRODUCT_NAME")).append("</td>");
                sb.append("<td>").append(rs.getString("MODEL")).append("</td>");
                sb.append("<td>").append(rs.getString("BRAND")).append("</td>");
                sb.append("<td>").append(rs.getString("ACTION_TYPE")).append("</td>");
                sb.append("<td>").append(rs.getInt("QUANTITY")).append("</td>");
                sb.append("<td>").append(rs.getString("BY_EMPLOYEE_ID")).append("</td>");
                sb.append("</tr>");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return sb.toString();
    }
}
