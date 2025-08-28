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
    <title>Cart and Receipt</title>
    <style>
        body { 
        font-family: Arial, sans-serif; 
        background: #f8f9fa; 
        padding: 20px; 
        background-image: url('images/mclbglogo.jpg');
         }
        h2 { 
        text-align: center; 
        color: white;
         }
        .cart-container {
            max-width: 800px;
             margin: auto; 
             background: white; 
             padding: 20px;
            border-radius: 12px; 
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        table { 
        width: 100%; 
        border-collapse: collapse; 
        margin-top: 15px;
         }
        th, td { 
        padding: 10px; 
        border: 1px solid #ccc; 
        text-align: center; 
        }
        th { 
        background: #007bff;
        color: white; }
        .btn {
            margin-top: 20px; 
            padding: 10px 20px; 
            font-size: 16px;
            background: #28a745; 
            color: white; 
            border: none; 
            border-radius: 6px; 
            cursor: pointer;
        }
        .btn:hover { 
        background: #218838;
         }
        .btn-clear { 
        background: #dc3545;
         }
        .btn-clear:hover { 
        background: #c82333; 
        }
        .qty-btn {
            padding: 4px 10px; 
            font-size: 14px; 
            margin: 0 5px; 
            cursor: pointer;
        }

        /* Modal Styles */
        #descriptionModal {
            display: none; 
            position: fixed; 
            top: 0; 
            left: 0;
            width: 100%; 
            height: 100%; 
            background: rgba(0,0,0,0.5);
            z-index: 1000;
        }
        #descriptionModalContent {
            background: #fff; 
            padding: 20px; 
            width: 400px;
            margin: 100px auto; 
            border-radius: 8px; 
            position: relative;
        }
        #descriptionModalContent textarea {
            width: 100%; 
            resize: none;
        }
        #descriptionModalContent button {
            margin-top: 10px;
        }
    </style>
</head>
<body>
<h2>RECEIPT- YOUR CART</h2>
<div class="cart-container" id="receiptContainer">
    <p><strong>Receipt No:</strong> <span id="receiptId"></span></p>
    <p><strong>Date/Time:</strong> <span id="timestamp"></span></p>

    <table id="cartTable">
        <thead>
        <tr>
            <th>Name</th>
            <th>Brand</th>
            <th>Model</th>
            <th>Quantity</th>
            <th>Action</th>
        </tr>
        </thead>
        <tbody></tbody>
    </table>

    <button class="btn" onclick="printReceipt();">Print Receipt</button>
    <button class="btn btn-clear" onclick="clearCart();">Clear Cart</button>

    <!-- Updated Form: triggers modal -->
    <form method="post" action="savereceiptserv" onsubmit="return showDescriptionPopup();">
        <input type="hidden" name="transactionId" id="transactionId" />
        <input type="hidden" name="timestamp" id="timestampInput" />
        <input type="hidden" name="receiptData" id="receiptData" />
        <input type="hidden" name="source" value="cart" />
        <input type="hidden" name="description" id="descriptionInput" />
        <input type="submit" value="Save Receipt" class="btn" />
    </form>
</div>

<!-- Description Modal -->
<div id="descriptionModal">
    <div id="descriptionModalContent">
        <h3>Enter Description / Issued By</h3>
        <textarea id="description" rows="4" placeholder="Enter description..." required></textarea>
        <div style="margin-top:15px; text-align:right;">
            <button onclick="submitWithDescription();" style="padding:8px 14px; background:#007bff; color:white; border:none; border-radius:4px;">Submit</button>
            <button onclick="closeModal();" style="padding:8px 14px; background:#ccc; color:black; border:none; border-radius:4px; margin-left:10px;">Cancel</button>
        </div>
    </div>
</div>

<script type="text/javascript">
    function getFormattedDate() {
        var d = new Date();
        function pad(n){return n<10 ? '0'+n : n;}
        return d.getFullYear() + "-" + pad(d.getMonth()+1) + "-" + pad(d.getDate()) + " " +
            pad(d.getHours()) + ":" + pad(d.getMinutes()) + ":" + pad(d.getSeconds());
    }

    function generateReceiptId() {
        return "ORD" + (new Date()).getTime();
    }

    function getCart() {
        var cartStr = localStorage.getItem("cart");
        if (!cartStr) return [];
        try {
            return JSON.parse(cartStr);
        } catch (e) {
            return [];
        }
    }

    function saveCart(cart) {
        localStorage.setItem("cart", JSON.stringify(cart));
    }

    function renderCart() {
        var cart = getCart();
        var tbody = document.querySelector("#cartTable tbody");
        tbody.innerHTML = "";

        for (var i = 0; i < cart.length; i++) {
            var item = cart[i];
            if (!item.quantity) item.quantity = 1;

            var tr = document.createElement("tr");
            tr.innerHTML =
                "<td>" + item.name + "</td>" +
                "<td>" + item.brand + "</td>" +
                "<td>" + item.model + "</td>" +
                "<td>" +
                    "<button class='qty-btn' onclick='changeQty(" + i + ", -1); return false;'>-</button>" +
                    "<span id='qty_" + i + "'>" + item.quantity + "</span>" +
                    "<button class='qty-btn' onclick='changeQty(" + i + ", 1); return false;'>+</button>" +
                "</td>" +
                "<td><button onclick='removeItem(" + i + "); return false;'>Remove</button></td>";
            tbody.appendChild(tr);
        }

        saveCart(cart);
    }

    function changeQty(index, delta) {
        var cart = getCart();
        if (!cart[index]) return;

        var newQty = cart[index].quantity + delta;
        if (newQty < 1) return;

        cart[index].quantity = newQty;
        saveCart(cart);
        document.getElementById("qty_" + index).innerText = newQty;
    }

    function removeItem(index) {
        var cart = getCart();
        if (!cart[index]) return;

        cart.splice(index, 1);
        saveCart(cart);
        renderCart();
    }

    function clearCart() {
        if(confirm("Are you sure you want to clear the cart?")) {
            localStorage.removeItem("cart");
            renderCart();
        }
    }

    function printReceipt() {
        window.print();
    }

    // New function to show modal
    function showDescriptionPopup() {
        if (getCart().length === 0) {
            alert("Your cart is empty! Cannot save.");
            return false;
        }
        document.getElementById("descriptionModal").style.display = "block";
        return false;
    }

    function closeModal() {
        document.getElementById("descriptionModal").style.display = "none";
    }

    function submitWithDescription() {
        var desc = document.getElementById("description").value.trim();
        if (!desc) {
            alert("Description is required!");
            return;
        }

        var cart = getCart();
        var parts = [];
        for (var i = 0; i < cart.length; i++) {
            var item = cart[i];
            parts.push(item.name + "|" + item.brand + "|" + item.model + "|" + item.quantity);
        }

        var transactionId = generateReceiptId();
        var timestamp = getFormattedDate();

        document.getElementById("receiptData").value = parts.join(";");
        document.getElementById("transactionId").value = transactionId;
        document.getElementById("timestampInput").value = timestamp;
        document.getElementById("descriptionInput").value = desc;

        document.getElementById("receiptId").innerText = transactionId;
        document.getElementById("timestamp").innerText = timestamp;

        localStorage.removeItem("cart");
        closeModal();
        document.querySelector("form").submit();
    }

    window.onload = function() {
        renderCart();
        document.getElementById("receiptId").innerText = "";
        document.getElementById("timestamp").innerText = "";
    };
</script>

</body>
</html>
