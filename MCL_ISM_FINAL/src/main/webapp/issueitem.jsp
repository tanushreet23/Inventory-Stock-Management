<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.dbUtil" %>

<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role))) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }

    Map<String, Set<String>> productModelMap = new LinkedHashMap<>();
    Map<String, Set<String>> productBrandMap = new LinkedHashMap<>();
    Map<String, String> productIdMap = new HashMap<>();

    Connection conn = dbUtil.getConnection();
    PreparedStatement ps = conn.prepareStatement("SELECT PRODUCT_ID, PRODUCT_NAME, MODEL, BRAND FROM PRODUCT_STOCK");
    ResultSet rs = ps.executeQuery();

    while (rs.next()) {
        String pname = rs.getString("PRODUCT_NAME");
        String model = rs.getString("MODEL");
        String brand = rs.getString("BRAND");
        String pid = rs.getString("PRODUCT_ID");

        productModelMap.computeIfAbsent(pname, k -> new LinkedHashSet<>()).add(model);
        productBrandMap.computeIfAbsent(pname, k -> new LinkedHashSet<>()).add(brand);

        String key = pname + "|" + model + "|" + brand;
        productIdMap.put(key, pid);
    }

    rs.close();
    ps.close();
    conn.close();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Issue Item</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: #eef3f9 url('images/mclbglogo.jpg') no-repeat center center fixed;
            background-size: cover;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .container {
            background: rgba(255, 255, 255, 0.95);
            padding: 30px;
            border-radius: 16px;
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
            max-width: 700px;
            margin-top: 60px;
        }

        h3 {
            font-weight: 600;
            color: #007bff;
            border-bottom: 2px solid #007bff;
            padding-bottom: 10px;
        }

        label.form-label {
            font-weight: 500;
            color: #333;
        }

        .form-select,
        .form-control {
            border-radius: 10px;
            transition: all 0.3s ease-in-out;
        }

        .form-select:focus,
        .form-control:focus {
            box-shadow: 0 0 0 0.2rem rgba(0, 123, 255, 0.25);
            border-color: #007bff;
        }

        button[type="submit"] {
            font-weight: 500;
            font-size: 16px;
            padding: 10px 0;
            border-radius: 10px;
        }

        #stockInfo {
            font-size: 14px;
            font-weight: 500;
        }

        #quantityError {
            font-size: 13px;
        }

        .toast-container {
            z-index: 1055;
        }

        .toast {
            border-radius: 8px;
        }

        @media (max-width: 768px) {
            .container {
                margin-top: 30px;
                padding: 20px;
            }

            h3 {
                font-size: 20px;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <h3 class="text-center mb-4">Issue Item</h3>
    <form action="saveissueitemserv" method="post" id="issueForm">

        <div class="mb-3">
            <label class="form-label">Product Name</label>
            <select id="productName" name="productName" class="form-select" onchange="updateModelBrand(); checkStock();" required>
                <option value="">Select Product</option>
                <% for (String pname : productModelMap.keySet()) { %>
                    <option value="<%= pname %>"><%= pname %></option>
                <% } %>
            </select>
        </div>

        <div class="mb-3">
            <label class="form-label">Model</label>
            <select id="model" name="model" class="form-select" onchange="checkStock();" required>
                <option value="">Select Model</option>
            </select>
        </div>

        <div class="mb-3">
            <label class="form-label">Brand</label>
            <select id="brand" name="brand" class="form-select" onchange="checkStock();" required>
                <option value="">Select Brand</option>
            </select>
        </div>

        <div class="mb-3">
            <label class="form-label">Quantity</label>
            <input type="number" id="quantity" name="quantity" class="form-control" required min="1">
        </div>

        <div class="mb-3">
            <label class="form-label">Description</label>
            <textarea name="description" class="form-control" rows="3"></textarea>
        </div>

        <input type="hidden" name="productId" id="productId">
        <input type="hidden" name="source" value="warehouse">

        <div id="stockInfo" class="mb-2 text-info"></div>
        <div id="quantityError" class="text-danger mb-2" style="display:none;"></div>

        <button type="submit" class="btn btn-primary w-100">Issue</button>
    </form>
</div>

<!-- Toast for Success -->
<div class="toast-container position-fixed top-0 end-0 p-3">
    <div id="toastSuccess" class="toast text-bg-success border-0" role="alert">
        <div class="d-flex">
            <div class="toast-body">Item issued successfully!</div>
            <button type="button" class="btn-close btn-close-white m-auto me-2" data-bs-dismiss="toast"></button>
        </div>
    </div>
</div>

<script>
    const productModelMap = {};
    const productBrandMap = {};
    const productIdMap = {};

    <% for (Map.Entry<String, Set<String>> entry : productModelMap.entrySet()) { %>
        productModelMap["<%= entry.getKey() %>"] = [<%= String.join(",", entry.getValue()).replaceAll("([^,]+)", "\"$1\"") %>];
    <% } %>

    <% for (Map.Entry<String, Set<String>> entry : productBrandMap.entrySet()) { %>
        productBrandMap["<%= entry.getKey() %>"] = [<%= String.join(",", entry.getValue()).replaceAll("([^,]+)", "\"$1\"") %>];
    <% } %>

    <% for (Map.Entry<String, String> entry : productIdMap.entrySet()) { %>
        productIdMap["<%= entry.getKey() %>"] = "<%= entry.getValue() %>";
    <% } %>

    function updateModelBrand() {
        const product = document.getElementById("productName").value;
        const modelSelect = document.getElementById("model");
        const brandSelect = document.getElementById("brand");

        modelSelect.innerHTML = '<option value="">Select Model</option>';
        brandSelect.innerHTML = '<option value="">Select Brand</option>';

        if (productModelMap[product]) {
            productModelMap[product].forEach(model => {
                const opt = document.createElement("option");
                opt.value = model;
                opt.textContent = model;
                modelSelect.appendChild(opt);
            });
        }

        if (productBrandMap[product]) {
            productBrandMap[product].forEach(brand => {
                const opt = document.createElement("option");
                opt.value = brand;
                opt.textContent = brand;
                brandSelect.appendChild(opt);
            });
        }
    }

    let availableStock = 0;

    function checkStock() {
        const pname = document.getElementById("productName").value;
        const model = document.getElementById("model").value;
        const brand = document.getElementById("brand").value;

        if (!pname || !model || !brand) return;

        const key = pname + "|" + model + "|" + brand;
        const pid = productIdMap[key];
        if (pid) {
            document.getElementById("productId").value = pid;
        }

        fetch("checkStockServlet?name=" + encodeURIComponent(pname) + "&model=" + encodeURIComponent(model) + "&brand=" + encodeURIComponent(brand))
            .then(res => res.text())
            .then(stock => {
                const stockInfo = document.getElementById("stockInfo");
                const submitBtn = document.querySelector("button[type='submit']");
                const qtyField = document.getElementById("quantity");

                if (isNaN(stock)) {
                    stockInfo.innerHTML = "<span class='text-danger'>Error fetching stock!</span>";
                    submitBtn.disabled = true;
                    return;
                }

                availableStock = parseInt(stock);
                qtyField.value = "";
                document.getElementById("quantityError").style.display = "none";

                if (availableStock <= 0) {
                    stockInfo.innerHTML = "<span class='text-danger'>Out of Stock!</span>";
                    submitBtn.disabled = true;
                } else if (availableStock <= 5) {
                    stockInfo.innerHTML = "<span class='text-warning'>Low Stock: Only " + availableStock + " left!</span>";
                    submitBtn.disabled = false;
                } else {
                    stockInfo.innerHTML = "Available stock: " + availableStock;
                    submitBtn.disabled = false;
                }
            });
    }

    document.getElementById("quantity").addEventListener("input", function () {
        const enteredQty = parseInt(this.value);
        const errorDiv = document.getElementById("quantityError");
        const submitBtn = document.querySelector("button[type='submit']");

        if (enteredQty > availableStock) {
            errorDiv.innerText = "Entered quantity exceeds available stock!";
            errorDiv.style.display = "block";
            submitBtn.disabled = true;
        } else {
            errorDiv.style.display = "none";
            submitBtn.disabled = false;
        }
    });

    window.addEventListener('DOMContentLoaded', () => {
        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('success') === '1') {
            new bootstrap.Toast(document.getElementById('toastSuccess')).show();
            setTimeout(() => {
                history.replaceState({}, "", location.pathname);
            }, 3000);
        }
    });
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>