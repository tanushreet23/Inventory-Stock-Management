package com.mcl.servlets;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import util.dbUtil;

@WebServlet("/getIssueDetailsServlet")
public class getIssueDetailsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public getIssueDetailsServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String transactionId = request.getParameter("transactionId");
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try (Connection conn = dbUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM ISSUEITEM WHERE TRANSACTION_ID = ?")) {

            ps.setString(1, transactionId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                out.println("<table class='table table-bordered'>");
                out.println("<tr><th>Transaction ID</th><td>" + rs.getString("TRANSACTION_ID") + "</td></tr>");
                out.println("<tr><th>Product</th><td>" + rs.getString("NAME") + "</td></tr>");
                out.println("<tr><th>Brand</th><td>" + rs.getString("BRAND") + "</td></tr>");
                out.println("<tr><th>Model</th><td>" + rs.getString("MODEL") + "</td></tr>");
                out.println("<tr><th>Quantity</th><td>" + rs.getInt("QUANTITY") + "</td></tr>");
                out.println("<tr><th>Description</th><td>" + rs.getString("DESCRIPTION") + "</td></tr>");
                out.println("<tr><th>Issued At</th><td>" + rs.getTimestamp("ISSUE_TIME") + "</td></tr>");
                out.println("</table>");
            } else {
                out.println("<p class='text-danger'>No details found for this transaction.</p>");
            }

            rs.close();

        } catch (Exception e) {
            e.printStackTrace();
            out.println("<p class='text-danger'>Server error: " + e.getMessage() + "</p>");
        } finally {
            out.close();
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
