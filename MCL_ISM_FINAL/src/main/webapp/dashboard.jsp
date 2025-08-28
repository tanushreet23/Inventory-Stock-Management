<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard - Stock Management System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
    <style>
        body {
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            background-color: #f4f6f9;
        }

        .sidebar {
            width: 240px;
            height: 100vh;
            position: fixed;
            background-color: #2c557f;
            padding-top: 20px;
            transition: width 0.3s ease;
            overflow-x: hidden;
        }

        .sidebar.collapsed {
            width: 70px;
        }

        .sidebar h2 {
            color: white;
            text-align: center;
            margin-bottom: 20px;
            transition: opacity 0.3s ease;
        }

        .sidebar.collapsed h2 {
            opacity: 0;
        }

        .sidebar a {
            display: flex;
            align-items: center;
            padding: 12px 20px;
            color: #ecf0f1;
            text-decoration: none;
            transition: background 0.3s;
        }

        .sidebar a:hover {
            background-color: #34495e;
        }

        .sidebar a i {
            width: 25px;
            min-width: 25px;
            text-align: center;
        }

        .sidebar a span {
            margin-left: 12px;
            transition: opacity 0.3s;
        }

        .sidebar.collapsed a span {
            opacity: 0;
        }

        .main {
            margin-left: 240px;
            padding: 20px;
            transition: margin-left 0.3s ease;
        }

        .main.collapsed {
            margin-left: 70px;
        }

        .top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            gap: 20px;
        }

        .top-bar button {
            background-color: #2980b9;
            border: none;
            color: white;
            padding: 10px 16px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
        }

        .top-bar button:hover {
            background-color: #1f618d;
        }

        .notification-icon,
        .cart-icon,
        .settings-icon {
            position: relative;
            cursor: pointer;
            color: #2c3e50;
        }

        .notification-icon .badge {
            position: absolute;
            top: -5px;
            right: -8px;
            background: red;
            color: white;
            font-size: 12px;
            padding: 2px 6px;
            border-radius: 50%;
        }

        .notification-dropdown {
            display: none;
            position: absolute;
            right: 0;
            top: 40px;
            background: white;
            width: 300px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            z-index: 1000;
            border-radius: 6px;
            overflow: hidden;
        }

        .notification-dropdown.show {
            display: block;
        }

        .notification-dropdown ul {
            list-style: none;
            margin: 0;
            padding: 0;
        }

        .notification-dropdown li {
            padding: 10px;
            border-bottom: 1px solid #ddd;
            cursor: pointer;
        }

        .notification-dropdown li:hover {
            background-color: #f0f0f0;
        }

        iframe {
            width: 100%;
            height: 80vh;
            border: none;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }

        .top-bar .info {
            font-weight: bold;
        }

        .top-right {
            display: flex;
            align-items: center;
            gap: 20px;
        }
    </style>
</head>
<body>

<div class="sidebar" id="sidebar">
    <h2>Dashboard</h2>
    <a href="#" onclick="goHome()"><i class="fas fa-home"></i><span>Home</span></a>
    <% if ("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role)) { %>
        <a href="#" onclick="loadPage('issueitem.jsp')"><i class="fas fa-paper-plane"></i><span>Issue Item</span></a>
    <% } %>
    <a href="#" onclick="loadPage('stockquantity.jsp')"><i class="fas fa-boxes"></i><span>Stocks</span></a>
    <a href="#" onclick="loadPage('viewreceipts.jsp')"><i class="fas fa-file-invoice"></i><span>Receipts</span></a>
    <a href="#" onclick="loadPage('return.jsp')"><i class="fas fa-undo"></i><span>Return Items</span></a>
    <a href="#" onclick="loadPage('return_receipts.jsp')"><i class="fas fa-receipt"></i><span>Return Receipts</span></a>
    <a href="#" onclick="loadPage('view_notifications.jsp')"><i class="fas fa-bell"></i><span>All Notifications</span></a>
    <% if ("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role)) { %>
        <a href="#" onclick="loadPage('lowstock.jsp')"><i class="fas fa-exclamation-triangle"></i><span>Low Stock</span></a>
    <% } %>
    <% if ("admin".equalsIgnoreCase(role)) { %>
        <a href="#" onclick="loadPage('addstock.jsp')"><i class="fas fa-plus-square"></i><span>Add Stock</span></a>
        <a href="#" onclick="loadPage('stockmovementlog.jsp')"><i class="fas fa-history"></i><span>Stock Movement Log</span></a>
        <a href="#" onclick="loadPage('analyticsdashboard.jsp')"><i class="fas fa-chart-pie"></i><span>Analytics Dashboard</span></a>
        <a href="#" onclick="loadPage('users.jsp')"><i class="fas fa-users-cog"></i><span>Users</span></a>
    <% } %>
</div>

<div class="main" id="main">
    <div class="top-bar">
        <button onclick="toggleSidebar()"><i class="fas fa-bars"></i></button>

        <div class="top-right">
            <div class="info">Welcome <%= empid %> | Role: <%= role %></div>

            <div class="notification-icon" onclick="toggleDropdown()">
                <i class="fas fa-bell fa-lg"></i>
                <span class="badge" id="notifCount">0</span>
                <div class="notification-dropdown" id="notifDropdown">
                    <ul id="notifList"></ul>
                </div>
            </div>

            <% if ("admin".equalsIgnoreCase(role) || "manager".equalsIgnoreCase(role)) { %>
            <div class="cart-icon" onclick="loadPage('cart.jsp')">
                <i class="fas fa-shopping-cart fa-lg"></i>
            </div>
            <% } %>

            <% if ("admin".equalsIgnoreCase(role)) { %>
            <div class="settings-icon" onclick="loadPage('setting.jsp')">
                <i class="fas fa-cogs fa-lg"></i>
            </div>
            <% } %>

            <form action="logout.jsp" method="post" style="display:inline;">
                <button type="submit">Logout</button>
            </form>
        </div>
    </div>

    <iframe id="contentFrame" src="home.jsp"></iframe>
</div>

<script>
    function loadPage(pageUrl) {
        document.getElementById("contentFrame").src = pageUrl;
    }

    function goHome() {
        document.getElementById("contentFrame").src = "home.jsp";
    }

    function toggleSidebar() {
        const sidebar = document.getElementById("sidebar");
        const main = document.getElementById("main");
        sidebar.classList.toggle("collapsed");
        main.classList.toggle("collapsed");
    }

    function toggleDropdown() {
        const dropdown = document.getElementById("notifDropdown");
        dropdown.classList.toggle("show");
    }

    function markNotificationAsRead(id, liElement) {
        fetch("markNotificationRead?id=" + id)
            .then(() => {
                liElement.remove();
                updateBadgeCount();
            });
    }

    function updateBadgeCount() {
        const notifList = document.getElementById("notifList");
        const badge = document.getElementById("notifCount");
        const count = notifList.children.length;
        badge.innerText = count;
        badge.style.display = count > 0 ? "inline-block" : "none";
    }

    function fetchNotifications() {
        fetch("getNotifications")
            .then(response => response.json())
            .then(data => {
                const notifList = document.getElementById("notifList");
                notifList.innerHTML = "";
                data.forEach(notif => {
                    const li = document.createElement("li");
                    li.innerText = notif.message;
                    li.onclick = () => markNotificationAsRead(notif.id, li);
                    notifList.appendChild(li);
                });
                updateBadgeCount();
            });
    }

    window.onload = function () {
        fetchNotifications();
        setInterval(fetchNotifications, 10000);
    };
</script>

<!-- Chatbot Widget Styles -->
<style>
  /* Container for the chatbot panel */
  #chatbot-container {
    position: fixed;
    bottom: 24px;
    right: 24px;
    z-index: 10000;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  }

  /* Chat icon button */
  #chatbot-icon {
    width: 56px;
    height: 56px;
    background: linear-gradient(135deg, #1a8cff, #0052cc);
    border-radius: 50%;
    box-shadow: 0 6px 15px rgba(26, 140, 255, 0.6);
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-size: 28px;
    user-select: none;
    transition: background 0.3s ease;
  }
  #chatbot-icon:hover {
    background: linear-gradient(135deg, #0052cc, #003d99);
  }

  /* The actual chatbot panel */
  #chatbot-panel {
    position: fixed;
    bottom: 24px;
    right: 24px;
    width: 360px;
    max-height: 500px;
    background: #ffffff;
    border-radius: 12px;
    box-shadow: 0 8px 24px rgba(0,0,0,0.15);
    display: flex;
    flex-direction: column;
    overflow: hidden;
    transform: translateX(110%);
    transition: transform 0.35s cubic-bezier(0.4, 0, 0.2, 1);
  }
  #chatbot-panel.open {
    transform: translateX(0);
  }

  #chatbot-header {
    background: linear-gradient(90deg, #0052cc, #1a8cff);
    color: white;
    font-weight: 600;
    font-size: 1.1rem;
    padding: 14px 20px;
    border-top-left-radius: 12px;
    border-top-right-radius: 12px;
    letter-spacing: 0.05em;
    box-shadow: inset 0 -2px 4px rgba(0,0,0,0.15);
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  #chatbot-close-btn {
    background: transparent;
    border: none;
    color: white;
    font-size: 24px;
    cursor: pointer;
    user-select: none;
  }
  #chatbot-close-btn:hover {
    color: #dcdcdc;
  }

  #chatbot-messages {
    flex: 1;
    padding: 16px 20px;
    font-size: 14px;
    line-height: 1.5;
    overflow-y: auto;
    background-color: #f9fafb;
    color: #333;
    scrollbar-width: thin;
    scrollbar-color: #c1c7d0 transparent;
  }
  #chatbot-messages::-webkit-scrollbar {
    width: 6px;
  }
  #chatbot-messages::-webkit-scrollbar-track {
    background: transparent;
  }
  #chatbot-messages::-webkit-scrollbar-thumb {
    background-color: #c1c7d0;
    border-radius: 3px;
  }

  .chatbot-message {
    margin-bottom: 12px;
    padding: 10px 14px;
    border-radius: 18px;
    max-width: 75%;
    word-wrap: break-word;
    white-space: pre-wrap;
  }
  .chatbot-message.user {
    background-color: #1a8cff;
    color: #fff;
    margin-left: auto;
    border-bottom-right-radius: 4px;
    box-shadow: 0 2px 6px rgba(26, 140, 255, 0.4);
  }
  .chatbot-message.bot {
    background-color: #e4e7eb;
    color: #2e2e2e;
    margin-right: auto;
    border-bottom-left-radius: 4px;
    box-shadow: 0 2px 6px rgba(228, 231, 235, 0.6);
  }

  #chatbot-input-area {
    display: flex;
    border-top: 1px solid #ddd;
    background: #fff;
    padding: 12px 16px;
    align-items: center;
  }

  #chatbot-input {
    flex: 1;
    border: 1px solid #ccc;
    border-radius: 20px;
    padding: 10px 18px;
    font-size: 14px;
    transition: border-color 0.2s ease;
    outline-offset: 2px;
    outline-color: transparent;
  }
  #chatbot-input:focus {
    border-color: #1a8cff;
    outline-color: #1a8cff;
  }

  #chatbot-send-btn {
    background-color: #1a8cff;
    border: none;
    color: white;
    font-weight: 600;
    padding: 10px 18px;
    margin-left: 12px;
    border-radius: 20px;
    cursor: pointer;
    transition: background-color 0.3s ease;
    user-select: none;
    box-shadow: 0 4px 12px rgba(26, 140, 255, 0.6);
  }
  #chatbot-send-btn:hover {
    background-color: #0052cc;
  }
</style>

<!-- Chatbot Container -->
<div id="chatbot-container">
  <div id="chatbot-icon" title="Open Chatbot">
    <i class="fas fa-comments"></i>
  </div>

  <div id="chatbot-panel" aria-hidden="true">
    <div id="chatbot-header">
      Inventory Chatbot
      <button id="chatbot-close-btn" aria-label="Close Chatbot">&times;</button>
    </div>
    <div id="chatbot-messages"></div>
    <div id="chatbot-input-area">
      <input type="text" id="chatbot-input" placeholder="Ask me anything..." autocomplete="off" aria-label="Chat input"/>
      <button id="chatbot-send-btn" aria-label="Send message">Send</button>
    </div>
  </div>
</div>

<!-- Chatbot Widget JS -->
<script>
  const chatbotIcon = document.getElementById('chatbot-icon');
  const chatbotPanel = document.getElementById('chatbot-panel');
  const closeBtn = document.getElementById('chatbot-close-btn');
  const messagesContainer = document.getElementById('chatbot-messages');
  const inputField = document.getElementById('chatbot-input');
  const sendBtn = document.getElementById('chatbot-send-btn');

  // Toggle chatbot panel visibility
  chatbotIcon.addEventListener('click', () => {
    chatbotPanel.classList.add('open');
    chatbotPanel.setAttribute('aria-hidden', 'false');
    inputField.focus();
  });

  closeBtn.addEventListener('click', () => {
    chatbotPanel.classList.remove('open');
    chatbotPanel.setAttribute('aria-hidden', 'true');
  });

  // Add message to chat box
  function addMessage(text, sender) {
    const msgDiv = document.createElement('div');
    msgDiv.classList.add('chatbot-message', sender);
    msgDiv.textContent = text;
    messagesContainer.appendChild(msgDiv);
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
  }

  // Send message to backend servlet
  function sendMessage() {
    const userMsg = inputField.value.trim();
    if (!userMsg) return;

    addMessage(userMsg, 'user');
    inputField.value = '';

    fetch('<%=request.getContextPath()%>/chatbot', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'message=' + encodeURIComponent(userMsg)
    })
    .then(response => response.json())
    .then(data => {
      addMessage(data.reply, 'bot');
    })
    .catch(() => {
      addMessage('Sorry, there was an error communicating with the chatbot.', 'bot');
    });
  }

  sendBtn.addEventListener('click', sendMessage);
  inputField.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') {
      sendMessage();
    }
  });
</script>

</body>

</html>
