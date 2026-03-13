<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mongodb.client.*, org.bson.Document, dao.MongoConnection" %>
<%
    // Ensure user is actually logged in
    String currentUser = (String) session.getAttribute("user");
    String currentRole = (String) session.getAttribute("role");
    
    if (currentUser == null) {
        response.sendRedirect("login.html");
        return;
    }

    // Connect to Mongo and set up role-based queries
    MongoDatabase db = MongoConnection.getDatabase();
    MongoCollection<Document> casesCollection = db.getCollection("cases");
    MongoCollection<Document> usersCollection = db.getCollection("users");

    Document query = new Document();
    if (currentRole != null && !currentRole.equals("Clerk")) {
        query.append(currentRole.toLowerCase(), currentUser);
    }

    long totalCases = casesCollection.countDocuments(query);
    
    Document pendingQuery = new Document(query).append("status", "Pending");
    long pendingCases = casesCollection.countDocuments(pendingQuery);
    
    Document closedQuery = new Document(query).append("status", "Closed");
    long closedCases = casesCollection.countDocuments(closedQuery);
    
    long totalAdvocates = usersCollection.countDocuments(new Document("role", "Advocate"));
%>

<!DOCTYPE html>
<html>
<head>
    <title>Dashboard - Judicial CMS</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="style.css">
    <style>
        .stat-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
            z-index: 1;
        }
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(45deg, rgba(255,255,255,0.1), transparent);
            z-index: -1;
        }
        .stat-card:hover { transform: translateY(-5px); box-shadow: 0 10px 25px rgba(0,0,0,0.1); }
        .text-pending { color: #f59e0b; }
        .text-closed { color: #10b981; }
        .bg-gradient-primary { background: linear-gradient(135deg, var(--primary), var(--secondary)); }
        .bg-gradient-warning { background: linear-gradient(135deg, #f59e0b, #fbbf24); }
        .bg-gradient-success { background: linear-gradient(135deg, #10b981, #34d399); }
        .bg-gradient-info { background: linear-gradient(135deg, #6366f1, #818cf8); }
        
        /* Adjusted container to account for fixed navbar */
        .main-container { margin-top: 100px; }
    </style>
</head>
<body class="bg-light">

<!-- Glass Navbar -->
<nav class="navbar navbar-expand-lg navbar-dark glass-nav fixed-top shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="dashboard.jsp"><i class="fa-solid fa-scale-balanced me-2 text-primary-light"></i>Judicial Dashboard</a>
        <div class="collapse navbar-collapse">
            <ul class="navbar-nav me-auto">
                <li class="nav-item"><a class="nav-link active" href="dashboard.jsp">Dashboard</a></li>
                <li class="nav-item"><a class="nav-link" href="cases.jsp">All Cases</a></li>
                <% if ("Judge".equals(currentRole) || "Clerk".equals(currentRole)) { %>
                <li class="nav-item"><a class="nav-link" href="addcase.jsp">Add Case</a></li>
                <% } %>
            </ul>
            <span class="navbar-text me-3 text-white">
                Welcome, <strong><%= currentUser %></strong> (<%= currentRole %>)
            </span>
            <a href="index.html" class="btn btn-outline-light btn-sm">Logout</a>
        </div>
    </div>
</nav>

<div class="container main-container">
    <div class="row g-4 mb-5">
        <div class="col-md-3">
            <div class="card stat-card text-center p-4 bg-gradient-primary text-white">
                <h2><%= totalCases %></h2>
                <p class="mb-0 fw-bold">Total Cases</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card stat-card text-center p-4 bg-gradient-warning text-dark">
                <h2><%= pendingCases %></h2>
                <p class="mb-0 fw-bold">Pending Cases</p>
            </div>
        </div>
        
        <% if ("Judge".equals(currentRole) || "Clerk".equals(currentRole)) { %>
        <div class="col-md-3">
            <div class="card stat-card text-center p-4 bg-gradient-success text-white">
                <h2><%= closedCases %></h2>
                <p class="mb-0 fw-bold">Closed Cases</p>
            </div>
        </div>
        <% } %>
        
        <% if ("Judge".equals(currentRole)) { %>
        <div class="col-md-3">
            <div class="card stat-card text-center p-4 bg-gradient-info text-white">
                <h2><%= totalAdvocates %></h2>
                <p class="mb-0 fw-bold">Advocates</p>
            </div>
        </div>
        <% } %>
    </div>

    <!-- Dynamic Recent Cases Table -->
    <div class="glass-card p-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h4 class="mb-0 fw-bold text-primary-dark">Recent Cases</h4>
            <a href="cases.jsp" class="btn btn-sm btn-outline-primary fw-bold">View All</a>
        </div>
        
        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead class="table-light">
                    <tr>
                        <th>Case Title</th>
                        <th>Hearing Date</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        // Fetch the latest 5 cases matching the query
                        for(Document d : casesCollection.find(query).limit(5)){
                            String status = d.getString("status");
                            String hearingDate = d.getString("hearing_date") != null ? d.getString("hearing_date") : "Not Scheduled";
                            if (status == null) status = "Pending"; // fallback for old records
                            
                            String badgeClass = status.equals("Closed") ? "bg-success" : "bg-warning text-dark";
                    %>
                    <tr>
                        <td class="fw-bold"><%= d.getString("title") %></td>
                        <td class="text-muted"><i class="fa-regular fa-calendar me-2"></i><%= hearingDate %></td>
                        <td><span class="badge <%= badgeClass %>"><%= status %></span></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>