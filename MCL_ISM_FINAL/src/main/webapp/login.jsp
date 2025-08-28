<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Login | Inventory Stock Management System</title>
  <link rel="stylesheet" href="loginstyle.css" />
</head>
<body>
  <div class="login-container">
    <img src="images/mcllogo.jpg" alt="Logo" class="logo" />
    <h2>Login to Inventory System</h2>

    <form action="loginserv" method="post">
      <input type="text" name="empid" placeholder="Username" required />
      <input type="password" name="pswd" placeholder="Password" required />
      <input type="submit" value="Submit" />
    </form>

    <% 
      String error = (String) request.getAttribute("error");
      if (error != null) {
    %>
      <div style="color:red; margin-top:10px;"><%= error %></div>
    <% } %>

    <p class="footer">
      Don't have an account? <a href="signup.jsp">Sign up</a>
    </p>
  </div>
</body>
</html>
