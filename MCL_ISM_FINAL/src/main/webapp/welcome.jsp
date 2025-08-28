<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Welcome | Inventory Management System</title>
  <link rel="stylesheet" href="welcomestyle.css" />
  <script type="text/javascript">
      setTimeout(function () {
        spinner.style.display = "none";
        document.getElementById("mainContent").style.display = "block";
      }, 1000);
  </script>
</head>
<body>
  <div id="spinner" class="spinner-wrapper">
    <div class="spinner"></div>
  </div>

  <div class="background" id="mainContent" style="display: none;">
    <div class="overlay"></div>
    <div class="welcome-container">
      <div class="welcome-card">
        <img src="images/mcllogo.jpg" alt="Logo" class="logo" />
        <h1>WELCOME TO</h1>
        <h2>Inventory <span>Management System</span></h2>
        <p>Effortless tracking. Smarter inventory. Better business.</p>
        <a href="login.jsp" class="btn">Get Started</a>
      </div>
    </div>
  </div>

  <footer>
    <p>&copy; 2025 InventorySoft Pvt. Ltd. | Contact: support@inventorysoft.com</p>
  </footer>
</body>
</html>
