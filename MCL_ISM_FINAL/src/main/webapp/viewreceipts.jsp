<%@ page import="java.sql.*, java.util.*, util.dbUtil" %>
<%@ page session="true" contentType="text/html;charset=UTF-8" language="java" %>
<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role) || "user".equalsIgnoreCase(role))) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
    
    // Alert for issue success message
    String issueSuccessMsg = (String) session.getAttribute("issueSuccessMsg");
    if (issueSuccessMsg != null) {
%>
<script>
    alert("<%= issueSuccessMsg.replace("\"", "\\\"") %>");
</script>
<%
        session.removeAttribute("issueSuccessMsg");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>View Receipts</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body style="background-image: url('images/mclbglogo.jpg');">
<div class="container mt-4">
    <h2 class="text-center mb-4" style="color:white;">ISSUED ITEMS</h2>

    <!-- Filters -->
    <form method="get" class="row g-2 mb-4">
        <div class="col-md-2">
            <input type="date" name="from" value="<%= request.getParameter("from") != null ? request.getParameter("from") : "" %>" class="form-control" placeholder="From Date">
        </div>
        <div class="col-md-2">
            <input type="date" name="to" value="<%= request.getParameter("to") != null ? request.getParameter("to") : "" %>" class="form-control" placeholder="To Date">
        </div>
        <div class="col-md-2">
            <select name="product" class="form-select">
                <option value="">All Products</option>
                <%
                    Connection conn = dbUtil.getConnection();
                    Statement stmt = conn.createStatement();
                    ResultSet rsProd = stmt.executeQuery("SELECT DISTINCT PRODUCT_NAME FROM PRODUCT_STOCK");
                    while (rsProd.next()) {
                        String pname = rsProd.getString(1);
                        String selected = pname.equals(request.getParameter("product")) ? "selected" : "";
                %>
                <option value="<%= pname %>" <%= selected %>><%= pname %></option>
                <%
                    }
                    rsProd.close(); stmt.close();
                %>
            </select>
        </div>
        <div class="col-md-2">
            <input type="text" name="brand" class="form-control" placeholder="Brand" value="<%= request.getParameter("brand") != null ? request.getParameter("brand") : "" %>">
        </div>
        <div class="col-md-2">
            <input type="text" name="model" class="form-control" placeholder="Model" value="<%= request.getParameter("model") != null ? request.getParameter("model") : "" %>">
        </div>
        <div class="col-md-2 d-grid">
            <button type="submit" class="btn btn-primary">Filter</button>
        </div>
    </form>

    <!-- Table -->
    <table class="table table-bordered table-hover">
        <thead class="table-dark">
        <tr>
            <th>Transaction ID</th>
            <th>Product</th>
            <th>Brand</th>
            <th>Model</th>
            <th>Quantity</th>
            <th>Issue Time</th>
            <th>Action</th>
        </tr>
        </thead>
        <tbody>
        <%
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                StringBuilder sql = new StringBuilder("SELECT * FROM ISSUEITEM WHERE 1=1");
                List<Object> params = new ArrayList<>();

                if ("user".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role)) {
                    sql.append(" AND PRODUCT_ID IN (SELECT PRODUCT_ID FROM PRODUCT_STOCK WHERE EMPLOYEE_ID = ?)");
                    params.add(empid);
                }

                String from = request.getParameter("from");
                String to = request.getParameter("to");
                String product = request.getParameter("product");
                String brand = request.getParameter("brand");
                String model = request.getParameter("model");

                if (from != null && !from.isEmpty()) {
                    sql.append(" AND ISSUE_TIME >= TO_DATE(?, 'YYYY-MM-DD')");
                    params.add(from);
                }

                if (to != null && !to.isEmpty()) {
                    sql.append(" AND ISSUE_TIME <= TO_DATE(?, 'YYYY-MM-DD') + 1");
                    params.add(to);
                }

                if (product != null && !product.isEmpty()) {
                    sql.append(" AND NAME = ?");
                    params.add(product);
                }

                if (brand != null && !brand.isEmpty()) {
                    sql.append(" AND BRAND LIKE ?");
                    params.add("%" + brand + "%");
                }

                if (model != null && !model.isEmpty()) {
                    sql.append(" AND MODEL LIKE ?");
                    params.add("%" + model + "%");
                }

                sql.append(" ORDER BY ISSUE_TIME DESC");

                ps = conn.prepareStatement(sql.toString());
                for (int i = 0; i < params.size(); i++) {
                    ps.setObject(i + 1, params.get(i));
                }

                rs = ps.executeQuery();
                while (rs.next()) {
        %>
        <tr>
            <td><%= rs.getString("TRANSACTION_ID") %></td>
            <td><%= rs.getString("NAME") %></td>
            <td><%= rs.getString("BRAND") %></td>
            <td><%= rs.getString("MODEL") %></td>
            <td><%= rs.getInt("QUANTITY") %></td>
            <td><%= rs.getTimestamp("ISSUE_TIME") %></td>
            <td>
                <button class="btn btn-sm btn-info" onclick="viewDetails('<%= rs.getString("TRANSACTION_ID") %>')">View</button>
            </td>
        </tr>
        <%
                }
            } catch (Exception e) {
                out.println("<tr><td colspan='7' class='text-danger'>Error: " + e.getMessage() + "</td></tr>");
            } finally {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            }
        %>
        </tbody>
    </table>
</div>

<!-- Modal -->
<div class="modal fade" id="detailsModal" tabindex="-1" aria-labelledby="detailsModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-dark text-white">
                <h5 class="modal-title" id="detailsModalLabel">Issue Item Details</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body" id="modalDetailsContent">Loading...</div>
        </div>
    </div>
</div>

<!-- Toast -->
<div class="position-fixed bottom-0 end-0 p-3" style="z-index: 9999">
    <div id="mainToast" class="toast border-0 text-white" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body" id="toastMsg"></div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    </div>
</div>

<script>
    function viewDetails(transactionId) {
        fetch('getIssueDetailsServlet?transactionId=' + encodeURIComponent(transactionId))
            .then(res => res.text())
            .then(data => {
                document.getElementById("modalDetailsContent").innerHTML = data;
                new bootstrap.Modal(document.getElementById("detailsModal")).show();
            })
            .catch(err => {
                document.getElementById("modalDetailsContent").innerHTML = "Error loading details.";
            });
    }

    // Toast Logic
    window.addEventListener("DOMContentLoaded", () => {
        const params = new URLSearchParams(window.location.search);
        const toastEl = document.getElementById('mainToast');
        const toastMsg = document.getElementById("toastMsg");
        const toast = new bootstrap.Toast(toastEl, { delay: 3000 });

        if (params.has("issued") && params.get("issued") === "success") {
            toastEl.classList.add("bg-success");
            toastMsg.textContent = "✅ Item issued successfully!";
            toast.show();
        }

        if (params.has("returned") && params.get("returned") === "success") {
            toastEl.classList.add("bg-success");
            toastMsg.textContent = "🔄 Item returned successfully!";
            toast.show();
        }

        if (params.has("error")) {
            toastEl.classList.add("bg-danger");
            const msg = {
                "insert_failed": "❌ Failed to insert item!",
                "db": "❌ Database error occurred!",
                "invalid_data": "⚠️ Invalid data submitted!"
            }[params.get("error")] || "❌ Unknown error.";
            toastMsg.textContent = msg;
            toast.show();
        }
    });
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
