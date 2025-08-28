package com.mcl.servlets;

import util.dbUtil;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.google.gson.Gson;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.time.Year;
import java.util.*;

@WebServlet("/analyticsdataservlet")
public class AnalyticsDataServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static class KPIResponse {
        int totalStock;
        int totalIssued;
        int totalReturned;
        int lowStockCount;
        List<StockLog> recentLogs;
        ChartData pieChart;
        BarChartData barChart;
    }

    private static class StockLog {
        String timestamp;
        String product;
        String model;
        String brand;
        String action;
        int quantity;
        String employee;
    }

    private static class ChartData {
        List<String> labels;
        List<Integer> data;
    }

    private static class BarChartData {
        List<String> labels;
        List<Integer> added;
        List<Integer> issued;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        KPIResponse kpi = new KPIResponse();

        try (Connection conn = dbUtil.getConnection()) {
            kpi.totalStock = getSingleInt(conn, "SELECT SUM(STOCK_QUANTITY) FROM PRODUCT_STOCK");
            kpi.totalIssued = getSingleInt(conn, "SELECT SUM(QUANTITY_CHANGED) FROM STOCK_AUDIT WHERE ACTION_TYPE = 'ISSUE'");
            kpi.totalReturned = getSingleInt(conn, "SELECT SUM(QUANTITY_CHANGED) FROM STOCK_AUDIT WHERE ACTION_TYPE = 'RETURN'");
            kpi.lowStockCount = getSingleInt(conn, "SELECT COUNT(*) FROM PRODUCT_STOCK WHERE STOCK_QUANTITY <= THRESHOLD");

            kpi.recentLogs = getRecentLogs(conn);
            kpi.pieChart = getPieChartData(conn);
            kpi.barChart = getBarChartData(conn);

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        out.print(new Gson().toJson(kpi));
        out.flush();
    }

    private int getSingleInt(Connection conn, String query) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private List<StockLog> getRecentLogs(Connection conn) throws SQLException {
        List<StockLog> logs = new ArrayList<>();
        String query = "SELECT * FROM (SELECT * FROM STOCK_MOVEMENT_LOG ORDER BY ACTION_TIMESTAMP DESC) WHERE ROWNUM <= 10";
        try (PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StockLog log = new StockLog();
                log.timestamp = rs.getTimestamp("ACTION_TIMESTAMP").toString();
                log.product = rs.getString("PRODUCT_NAME");
                log.model = rs.getString("MODEL");
                log.brand = rs.getString("BRAND");
                log.action = rs.getString("ACTION_TYPE");
                log.quantity = rs.getInt("QUANTITY");
                log.employee = rs.getString("BY_EMPLOYEE_ID");
                logs.add(log);
            }
        }
        return logs;
    }

    private ChartData getPieChartData(Connection conn) throws SQLException {
        ChartData chart = new ChartData();
        chart.labels = new ArrayList<>();
        chart.data = new ArrayList<>();

        String query = "SELECT PRODUCT_NAME, SUM(STOCK_QUANTITY) FROM PRODUCT_STOCK GROUP BY PRODUCT_NAME";
        try (PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                chart.labels.add(rs.getString(1));
                chart.data.add(rs.getInt(2));
            }
        }
        return chart;
    }

    private BarChartData getBarChartData(Connection conn) throws SQLException {
        BarChartData chart = new BarChartData();
        chart.labels = Arrays.asList("Jan", "Feb", "Mar", "Apr", "May", "Jun",
                                     "Jul", "Aug", "Sep", "Oct", "Nov", "Dec");
        chart.added = new ArrayList<>(Collections.nCopies(12, 0));
        chart.issued = new ArrayList<>(Collections.nCopies(12, 0));

        int currentYear = Year.now().getValue();

        String query = "SELECT EXTRACT(MONTH FROM ACTION_TIMESTAMP) AS MONTH, ACTION_TYPE, SUM(QUANTITY_CHANGED) AS TOTAL " +
                       "FROM STOCK_AUDIT WHERE EXTRACT(YEAR FROM ACTION_TIMESTAMP) = ? " +
                       "GROUP BY EXTRACT(MONTH FROM ACTION_TIMESTAMP), ACTION_TYPE";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, currentYear);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int month = rs.getInt("MONTH") - 1; // zero-indexed
                String type = rs.getString("ACTION_TYPE");
                int total = rs.getInt("TOTAL");

                if ("ADD".equalsIgnoreCase(type)) {
                    chart.added.set(month, total);
                } else if ("ISSUE".equalsIgnoreCase(type)) {
                    chart.issued.set(month, total);
                }
            }
        }

        return chart;
    }
}
