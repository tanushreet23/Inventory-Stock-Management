<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="util.dbUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String empid = (String) session.getAttribute("empid");
    String role = (String) session.getAttribute("role");

    if (empid == null || role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!"admin".equalsIgnoreCase(role)) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Add Stock</title>
    <meta charset="UTF-8">
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f0f4f8 url('images/mclbglogo.jpg') no-repeat center center fixed;
            background-size: cover;
            padding: 30px;
        }
        form {
            background: rgba(255, 255, 255, 0.96);
            padding: 30px;
            max-width: 520px;
            margin: auto;
            border-radius: 12px;
            box-shadow: 0 6px 20px rgba(0,0,0,0.1);
        }
        h2 {
            text-align: center;
            color: #2c3e50;
        }
        label {
            display: block;
            margin-top: 15px;
            font-weight: bold;
            color: #2c3e50;
        }
        select, input[type=number], input[type=text], input[type=file] {
            width: 100%;
            padding: 10px;
            margin-top: 6px;
            border: 1px solid #ccc;
            border-radius: 6px;
            transition: 0.2s ease;
        }
        input[type=submit] {
            margin-top: 25px;
            width: 100%;
            background: #3498db;
            color: white;
            padding: 12px;
            border: none;
            border-radius: 6px;
            font-size: 16px;
            cursor: pointer;
        }
        input[type=submit]:hover {
            background: #2471a3;
        }
        .message {
            text-align: center;
            margin-bottom: 20px;
            font-weight: bold;
        }
        .error { color: red; }
        .success { color: green; }
    </style>

    <script>
        function loadBrands() {
            const productName = document.getElementById("product").value;
            const makeSelect = document.getElementById("make");
            const modelSelect = document.getElementById("model");

            makeSelect.innerHTML = '<option value="">-- Select Make --</option>';
            modelSelect.innerHTML = '<option value="">-- Select Model --</option>';

            if (productName === "") return;

            fetch("getBrandsServlet?productName=" + encodeURIComponent(productName))
                .then(response => {
                    if (!response.ok) throw new Error("Brand fetch failed");
                    return response.json();
                })
                .then(data => {
                    data.forEach(brand => {
                        const option = document.createElement("option");
                        option.value = brand;
                        option.text = brand;
                        makeSelect.appendChild(option);
                    });
                })
                .catch(error => console.error("Brand load error:", error));
        }

        function loadModels() {
            const productName = document.getElementById("product").value;
            const brand = document.getElementById("make").value;
            const modelSelect = document.getElementById("model");

            modelSelect.innerHTML = '<option value="">-- Select Model --</option>';

            if (productName === "" || brand === "") return;

            fetch("getModelsServlet?productName=" + encodeURIComponent(productName) + "&brand=" + encodeURIComponent(brand))
                .then(response => {
                    if (!response.ok) throw new Error("Model fetch failed");
                    return response.json();
                })
                .then(data => {
                    data.forEach(model => {
                        const option = document.createElement("option");
                        option.value = model;
                        option.text = model;
                        modelSelect.appendChild(option);
                    });
                })
                .catch(error => console.error("Model load error:", error));
        }

        function toggleNewProductFields() {
            const show = document.getElementById("newProductCheckbox").checked;
            document.getElementById("existingProductFields").style.display = show ? "none" : "block";
            document.getElementById("newProductFields").style.display = show ? "block" : "none";
        }
    </script>
</head>
<body>

<%
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    Set<String> productNames = new LinkedHashSet<>();

    try {
        con = dbUtil.getConnection();
        ps = con.prepareStatement("SELECT DISTINCT PRODUCT_NAME FROM PRODUCT_STOCK ORDER BY PRODUCT_NAME");
        rs = ps.executeQuery();
        while (rs.next()) {
            productNames.add(rs.getString("PRODUCT_NAME"));
        }
    } catch (Exception e) {
        out.println("<div class='error'>Error loading products: " + e.getMessage() + "</div>");
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (con != null) try { con.close(); } catch (SQLException e) {}
    }
%>

<div class="message">
    <% if (request.getParameter("error") != null) { %>
        <span class="error"><%= request.getParameter("error") %></span>
    <% } else if (request.getParameter("success") != null) { %>
        <span class="success"><%= request.getParameter("success") %></span>
    <% } %>
</div>

<form action="stockquantityserv" method="post" enctype="multipart/form-data">
    <h2>Add Stock</h2>

    <label>
        <input type="checkbox" id="newProductCheckbox" onclick="toggleNewProductFields()"> Add New Product
    </label>

    <div id="existingProductFields">
        <label for="product">Product Name:</label>
        <select id="product" name="productName" onchange="loadBrands()" required>
            <option value="">-- Select Product --</option>
            <% for (String name : productNames) { %>
                <option value="<%= name %>"><%= name %></option>
            <% } %>
        </select>

        <label for="make">Make:</label>
        <select id="make" name="make" onchange="loadModels()" required>
            <option value="">-- Select Make --</option>
        </select>

        <label for="model">Model:</label>
        <select id="model" name="model" required>
            <option value="">-- Select Model --</option>
        </select>
    </div>

    <div id="newProductFields" style="display: none;">
        <label for="newProductName">New Product Name:</label>
        <input type="text" name="newProductName" id="newProductName" />

        <label for="newMake">New Make:</label>
        <input type="text" name="newMake" id="newMake" />

        <label for="newModel">New Model:</label>
        <input type="text" name="newModel" id="newModel" />

        <label for="productImage">Upload Product Image:</label>
        <input type="file" name="productImage" id="productImage" accept="image/*" />
    </div>

    <label for="newStock">New Stock Quantity:</label>
    <input type="number" name="newStock" id="newStock" min="1" required />

    <input type="submit" value="Update Stock" />
</form>

</body>
</html>
