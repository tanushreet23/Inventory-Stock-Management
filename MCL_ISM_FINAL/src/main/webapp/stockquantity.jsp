<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
%>



<%@ page import="java.sql.*, java.util.*, util.dbUtil" %>

<!DOCTYPE html>
<html>
<head>
    <title>Product Catalog</title>
    <style>
        body { font-family: Arial, sans-serif;
        	   background: #f9f9f9; 
        	   background-image: url('images/mclbglogo.jpg'); 
        	   }
        .catalog-container { 
        display: flex; 
        flex-wrap: wrap; 
        justify-content: center; 
        }
        .card {
            width: 240px; margin: 15px; padding: 15px;
            background: white; border-radius: 8px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        .card img { width: 100%; 
        			height: 160px; 
        			object-fit: cover; 
        			border-radius: 6px;
        			}
        .btn {
            padding: 5px 10px; margin: 3px;
            background-color: #007bff; color: white;
            border: none; border-radius: 4px;
            cursor: pointer;
        }
        .btn:hover { background-color: #0056b3; }
        .cart-wrapper {
            position: fixed; top: 20px; right: 20px; z-index: 1000;
        }
        .cart-float {
            width: 48px; 
            height: 48px; 
            border-radius: 50%;
            background: #28a745; 
            color: white; 
            text-align: center;
            line-height: 48px; 
            font-size: 24px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.3);
            cursor: pointer; 
            position: relative;
        }
        .cart-img { height: 50px; border-radius: 50%; }
        .cart-count {
            position: absolute; 
            top: -6px; 
            right: -6px;
            width: 18px; 
            height: 18px;
            background: red; 
            color: white;
            font-size: 12px; 
            text-align: center;
            line-height: 18px; 
            border-radius: 50%;
        }
        .cart-preview {
            display: none; 
            position: absolute;
            top: 60px; 
            right: 0; 
            width: 220px;
            background: white; 
            border: 1px solid #ccc;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
            padding: 10px; 
            font-size: 13px; 
            color: #333;
        }
        .cart-wrapper:hover .cart-preview { display: block; }
        .cart-preview ul { padding: 0; margin: 0; list-style: none; }
        .cart-preview li { padding: 5px 0; border-bottom: 1px solid #eee; }
        .filters { text-align: center; margin: 20px 0; }
        .filters input, .filters select { padding: 5px; margin: 5px; }
        form.stock-update-form {
            margin-top: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 5px;
        }
        form.stock-update-form input[type=number] {
            width: 70px;
            padding: 4px;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
    </style>
    <script type="text/javascript">
        function addToCart(productId, name, brand, model) {
            var cart = [];
            var stored = localStorage.getItem("cart");
            if (stored != null) {
                cart = JSON.parse(stored);
            }
            var exists = false;
            for (var i = 0; i < cart.length; i++) {
                if (cart[i].productId === productId) {
                    exists = true;
                    break;
                }
            }
            if (!exists) {
                cart.push({ productId: productId, name: name, brand: brand, model: model });
                localStorage.setItem("cart", JSON.stringify(cart));
                updateCartCount();
                alert("Added to cart!");
            } else {
                alert("Already in cart.");
            }
        }

        function updateCartCount() {
            var stored = localStorage.getItem("cart");
            var cart = stored ? JSON.parse(stored) : [];
            document.getElementById("cartCount").innerHTML = cart.length;

            var list = document.getElementById("cartPreviewList");
            list.innerHTML = "";
            for (var i = 0; i < cart.length; i++) {
                var li = document.createElement("li");
                li.appendChild(document.createTextNode(cart[i].name + " (" + cart[i].brand + ")"));
                list.appendChild(li);
            }
        }

        function goToCart() {
            window.location.href = "<%= request.getContextPath() %>/cart.jsp";
        }

        function filterProducts() {
            var brand = document.getElementById("brandSelect").value.toLowerCase();
            var model = document.getElementById("modelSelect").value.toLowerCase();
            var search = document.getElementById("searchInput").value.toLowerCase();
            var minStock = document.getElementById("minStock").value;
            var maxStock = document.getElementById("maxStock").value;
            var cards = document.getElementsByClassName("card");
            for (var i = 0; i < cards.length; i++) {
                var card = cards[i];
                var cardBrand = card.getAttribute("data-brand").toLowerCase();
                var cardModel = card.getAttribute("data-model").toLowerCase();
                var cardName = card.getAttribute("data-name").toLowerCase();
                var cardStock = parseInt(card.getAttribute("data-stock"));
                var match = true;
                if (brand && cardBrand !== brand) match = false;
                if (model && cardModel !== model) match = false;
                if (search && cardName.indexOf(search) === -1) match = false;
                if (minStock && cardStock < parseInt(minStock)) match = false;
                if (maxStock && cardStock > parseInt(maxStock)) match = false;
                card.style.display = match ? "block" : "none";
            }
        }

        function resetFilters() {
            document.getElementById("searchInput").value = "";
            document.getElementById("brandSelect").value = "";
            document.getElementById("modelSelect").value = "";
            document.getElementById("minStock").value = "";
            document.getElementById("maxStock").value = "";
            filterProducts();
        }

        window.onload = updateCartCount;
    </script>
</head>
<body>
<h2 style="text-align: center; color:white ">PRODUCT CATALOGUE</h2>

<%
    Connection con = null;
    Statement stmt = null;
    ResultSet rs = null;
    Set<String> brandSet = new java.util.HashSet<String>();
    Set<String> modelSet = new java.util.HashSet<String>();
    try {
        con = dbUtil.getConnection();
        stmt = con.createStatement();
        rs = stmt.executeQuery("SELECT * FROM PRODUCT_STOCK");
        List<Map<String, Object>> products = new ArrayList<Map<String, Object>>();
        while (rs.next()) {
            Map<String, Object> item = new HashMap<String, Object>();
            item.put("productId", rs.getString("PRODUCT_ID"));
            item.put("name", rs.getString("PRODUCT_NAME"));
            item.put("brand", rs.getString("BRAND"));
            item.put("model", rs.getString("MODEL"));
            item.put("stock", rs.getInt("STOCK_QUANTITY"));
            item.put("imagePath", rs.getString("IMAGE_PATH"));
            brandSet.add((String) item.get("brand"));
            modelSet.add((String) item.get("model"));
            products.add(item);
        }
        rs.close();
        stmt.close();
%>

<div class="filters">
    <input type="text" id="searchInput" onkeyup="filterProducts()" placeholder="Search by name">
    <select id="brandSelect" onchange="filterProducts()">
        <option value="">Filter by brand</option>
        <%
            for (String b : brandSet) {
        %>
        <option value="<%= b %>"><%= b %></option>
        <%
            }
        %>
    </select>
    <select id="modelSelect" onchange="filterProducts()">
        <option value="">Filter by model</option>
        <%
            for (String m : modelSet) {
        %>
        <option value="<%= m %>"><%= m %></option>
        <%
            }
        %>
    </select>
    <input type="number" id="minStock" placeholder="Min Stock" oninput="filterProducts()">
    <input type="number" id="maxStock" placeholder="Max Stock" oninput="filterProducts()">
    <button onclick="resetFilters()" class="btn" style="background-color: #6c757d;">Reset Filters</button>
</div>

<div class="catalog-container">
<%
        for (Map<String, Object> item : products) {
            String productId = (String) item.get("productId");
            String name = (String) item.get("name");
            String brand = (String) item.get("brand");
            String model = (String) item.get("model");
            int stock = (Integer) item.get("stock");
            String imagePath = (String) item.get("imagePath");
            String imageUrl = request.getContextPath() + "/images/" + imagePath;
%>
    <div class="card" data-brand="<%= brand %>" data-model="<%= model %>" data-name="<%= name %>" data-stock="<%= stock %>">
        <img src="<%= imageUrl %>" alt="Image">
        <h4><%= name %></h4>
        <p><strong>Brand:</strong> <%= brand %><br><strong>Model:</strong> <%= model %></p>
        <p><strong>Stock:</strong> <%= stock > 0 ? stock : "Out of Stock" %></p>
        <% if (stock > 0 && stock < 5) { %>
            <p style="color: red; font-weight: bold;">Low Stock!</p>
        <% } %>
        <button class="btn" onclick="addToCart('<%= productId %>', '<%= name %>', '<%= brand %>', '<%= model %>')">Add to Cart</button>
    </div>
<%
        }
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (stmt != null) stmt.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }
%>
</div>

<div class="cart-wrapper">
    <div class="cart-float" onclick="goToCart()">
        <img src="<%= request.getContextPath() %>/webapp/images/cart.png" class="cart-img" alt="Cart">
        <div class="cart-count" id="cartCount">0</div>
    </div>
    <div class="cart-preview">
        <strong>Cart Preview:</strong>
        <ul id="cartPreviewList"></ul>
    </div>
</div>

</body>
</html>
