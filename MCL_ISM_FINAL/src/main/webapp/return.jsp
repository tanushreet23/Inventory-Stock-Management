<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page session="true" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Return Damaged Product</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f2f2f2;
            padding: 20px;
        }

        h2 {
            text-align: center;
            color: #333;
        }

        form {
            background: #fff;
            padding: 25px;
            margin: auto;
            max-width: 600px;
            border-radius: 8px;
            box-shadow: 0 0 12px rgba(0, 0, 0, 0.1);
        }

        label {
            font-weight: bold;
            display: block;
            margin-top: 15px;
        }

        input, textarea {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            border: 1px solid #ccc;
            border-radius: 6px;
        }

        button {
            margin-top: 20px;
            padding: 10px 20px;
            background: #007bff;
            border: none;
            color: white;
            border-radius: 6px;
            cursor: pointer;
        }

        button:hover {
            background: #0056b3;
        }

        /* Removed .message and .error styles as not needed now */
    </style>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />

    <script>
        function fetchDetails() {
            var transactionId = document.getElementById("transactionId").value.trim();

            if (transactionId === "") return;

            fetch("fetchTransactionDetails?transactionId=" + encodeURIComponent(transactionId))
                .then(response => response.json())
                .then(data => {
                    if (data.error) {
                        document.getElementById("productName").value = "";
                        document.getElementById("brand").value = "";
                        document.getElementById("model").value = "";
                        alert("No transaction found!");
                    } else {
                        document.getElementById("productName").value = data.productName || "";
                        document.getElementById("brand").value = data.brand || "";
                        document.getElementById("model").value = data.model || "";
                    }
                })
                .catch(error => {
                    console.error("Error:", error);
                });
        }
    </script>
</head>
<body>

<h2>Return Damaged Product</h2>

<%
    String empid = (String) session.getAttribute("empid");
    if (empid == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<form action="returnserv" method="post">
    <input type="hidden" name="empid" value="<%= empid %>" />

    <label for="transactionId">Transaction ID:</label>
    <input type="text" id="transactionId" name="transactionId" onblur="fetchDetails()" required />

    <label for="productName">Product Name:</label>
    <input type="text" id="productName" name="productName" readonly required />

    <label for="brand">Brand:</label>
    <input type="text" id="brand" name="brand" readonly />

    <label for="model">Model:</label>
    <input type="text" id="model" name="model" readonly />

    <label for="description">Description of Damage:</label>
    <textarea name="description" required></textarea>

    <button type="submit">Submit Return</button>
</form>

<!-- Toast Container -->
<div class="position-fixed bottom-0 end-0 p-3" style="z-index: 9999">
    <div id="returnToast" class="toast border-0 text-white" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body" id="toastMsg"></div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    window.addEventListener("DOMContentLoaded", () => {
        const params = new URLSearchParams(window.location.search);
        const toastEl = document.getElementById('returnToast');
        const toastMsg = document.getElementById("toastMsg");
        const toast = new bootstrap.Toast(toastEl, { delay: 3000 });

        if (params.has("success") && params.get("success") === "true") {
            toastEl.classList.add("bg-success");
            toastMsg.textContent = "✅ Return submitted successfully!";
            toast.show();
        } else if (params.has("error")) {
            toastEl.classList.add("bg-danger");
            let msg = "❌ Error submitting return.";
            if(params.get("error") === "not_found") {
                msg = "⚠️ Product not found.";
            }
            toastMsg.textContent = msg;
            toast.show();
        }
    });
</script>

</body>
</html>
