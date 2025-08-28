<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page session="true" %>
<%
    String role = (String) session.getAttribute("role");
    if (role == null || !"admin".equalsIgnoreCase(role)) {
        response.sendRedirect("unauthorized.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Inventory Analytics Dashboard</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            margin: 20px;
            background: #f4f8fb;
            color: #333;
        }

        h1, h2 {
            color: #2c3e50;
        }

        .kpi-container {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 30px;
        }

        .kpi-box {
            background: #fff;
            border: 1px solid #ddd;
            border-radius: 8px;
            padding: 20px;
            flex: 1;
            min-width: 180px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1);
        }

        .kpi-box h3 {
            margin: 0 0 10px;
            font-size: 18px;
            color: #555;
        }

        .kpi-box p {
            font-size: 24px;
            font-weight: bold;
            color: #27ae60;
        }

        .chart-section {
            margin-top: 40px;
        }

        canvas {
            background: #fff;
            padding: 10px;
            border-radius: 10px;
            margin-bottom: 40px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
        }

        th, td {
            padding: 10px;
            border: 1px solid #ddd;
        }

        th {
            background: #2980b9;
            color: white;
        }

        tbody tr:nth-child(even) {
            background: #f2f2f2;
        }
    </style>
</head>
<body>
    <h1>Inventory Analytics Dashboard</h1>

    <!-- KPIs -->
    <div class="kpi-container">
        <div class="kpi-box">
            <h3>Total Stock</h3>
            <p id="totalStock">0</p>
        </div>
        <div class="kpi-box">
            <h3>Total Issued</h3>
            <p id="totalIssued">0</p>
        </div>
        <div class="kpi-box">
            <h3>Total Returned</h3>
            <p id="totalReturned">0</p>
        </div>
        <div class="kpi-box">
            <h3>Low Stock Alerts</h3>
            <p id="lowStock">0</p>
        </div>
    </div>

    <!-- Charts -->
    <div class="chart-section">
        <h2>Stock Distribution (Pie Chart)</h2>
        <canvas id="pieChart" width="400" height="200"></canvas>

        <h2>Monthly Stock Movement (Bar Chart)</h2>
        <canvas id="barChart" width="600" height="300"></canvas>
    </div>

    <!-- Logs -->
    <h2>Recent Stock Activity</h2>
    <table id="recentLogsTable">
        <thead>
            <tr>
                <th>Timestamp</th>
                <th>Product</th>
                <th>Model</th>
                <th>Brand</th>
                <th>Action</th>
                <th>Quantity</th>
                <th>Employee</th>
            </tr>
        </thead>
        <tbody>
            <!-- Filled dynamically via JS -->
        </tbody>
    </table>

    <!-- JavaScript to Load Analytics -->
    <script>
        document.addEventListener("DOMContentLoaded", function () {
            fetch('analyticsdataservlet')
                .then(response => response.json())
                .then(data => {
                    // KPIs
                    document.getElementById('totalStock').textContent = data.totalStock || 0;
                    document.getElementById('totalIssued').textContent = data.totalIssued || 0;
                    document.getElementById('totalReturned').textContent = data.totalReturned || 0;
                    document.getElementById('lowStock').textContent = data.lowStockCount || 0;

                    // Pie Chart
                    const pieCtx = document.getElementById('pieChart').getContext('2d');
                    new Chart(pieCtx, {
                        type: 'pie',
                        data: {
                            labels: data.pieChart.labels,
                            datasets: [{
                                data: data.pieChart.data,
                                backgroundColor: [
                                    '#4CAF50', '#2196F3', '#FFC107', '#FF5722',
                                    '#9C27B0', '#00BCD4', '#8BC34A', '#FF9800'
                                ]
                            }]
                        }
                    });

                    // Bar Chart
                    const barCtx = document.getElementById('barChart').getContext('2d');
                    new Chart(barCtx, {
                        type: 'bar',
                        data: {
                            labels: data.barChart.labels,
                            datasets: [
                                {
                                    label: 'Stock Added',
                                    data: data.barChart.added,
                                    backgroundColor: '#4CAF50'
                                },
                                {
                                    label: 'Stock Issued',
                                    data: data.barChart.issued,
                                    backgroundColor: '#F44336'
                                }
                            ]
                        },
                        options: {
                            responsive: true,
                            plugins: {
                                legend: { position: 'top' },
                                title: {
                                    display: true,
                                    text: 'Monthly Stock Movement (Current Year)'
                                }
                            }
                        }
                    });

                    // Logs
                    const tbody = document.querySelector("#recentLogsTable tbody");
                    tbody.innerHTML = ""; // Clear old rows
                    data.recentLogs.forEach(log => {
                        const row = document.createElement("tr");
                        row.innerHTML = `
                            <td>${log.timestamp}</td>
                            <td>${log.product}</td>
                            <td>${log.model}</td>
                            <td>${log.brand}</td>
                            <td>${log.action}</td>
                            <td>${log.quantity}</td>
                            <td>${log.employee}</td>`;
                        tbody.appendChild(row);
                    });
                })
                .catch(error => {
                    console.error('Error loading analytics:', error);
                });
        });
    </script>
</body>
</html>
