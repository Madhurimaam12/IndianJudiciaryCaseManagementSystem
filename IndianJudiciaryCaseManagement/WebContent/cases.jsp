<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mongodb.client.*, org.bson.Document, dao.MongoConnection" %>
<%
    // Connect to Mongo and fetch cases based on role
    MongoDatabase db = MongoConnection.getDatabase();
    MongoCollection<Document> casesCollection = db.getCollection("cases");
    
    String userRole = (String) session.getAttribute("role");
    String userName = (String) session.getAttribute("user");
    
    Document query = new Document();
    if (userRole != null && !userRole.equals("Clerk")) {
        // Advocate, Judge, and Client only see their specific cases
        query.append(userRole.toLowerCase(), userName);
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>All Cases - Judicial CMS</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="style.css">
    <style>
        .main-container { margin-top: 100px; }
        .dataTables_wrapper .dataTables_filter input {
            border: 1px solid rgba(255,255,255,0.3);
            border-radius: 8px;
            padding: 5px 15px;
            background: rgba(255,255,255,0.5);
            backdrop-filter: blur(5px);
        }
    </style>
</head>
<body class="bg-light">

<!-- Glass Navbar -->
<nav class="navbar navbar-expand-lg navbar-dark glass-nav fixed-top shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="dashboard.jsp"><i class="fa-solid fa-scale-balanced me-2 text-primary-light"></i>Judicial Dashboard</a>
        <div class="collapse navbar-collapse">
            <ul class="navbar-nav me-auto">
                <li class="nav-item"><a class="nav-link" href="dashboard.jsp">Dashboard</a></li>
                <li class="nav-item"><a class="nav-link active" href="cases.jsp">All Cases</a></li>
                <% if ("Judge".equals(userRole) || "Clerk".equals(userRole)) { %>
                <li class="nav-item"><a class="nav-link" href="addcase.jsp">Add Case</a></li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<div class="container main-container mb-5">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2 class="mb-0 fw-bold text-primary-dark">
            <%= (userRole != null && userRole.equals("Clerk")) ? "All Registered Cases" : "My Cases" %>
        </h2>
        <% if ("Judge".equals(userRole) || "Clerk".equals(userRole)) { %>
            <a href="addcase.jsp" class="btn btn-primary fw-bold"><i class="fa-solid fa-plus me-2"></i>New Case</a>
        <% } %>
    </div>

    <div class="glass-card p-4">
        <div class="table-responsive">
            <table id="casesTable" class="table table-hover align-middle">
                <thead class="table-dark">
                    <tr>
                        <th>Case Title</th>
                        <th>Client</th>
                        <th>Advocate</th>
                        <th>Judge</th>
                        <th>Hearing Date</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        for(Document d : casesCollection.find(query)){
                            String title = d.getString("title");
                            String client = d.getString("client") != null ? d.getString("client") : "-";
                            String advocate = d.getString("advocate") != null ? d.getString("advocate") : "-";
                            String judge = d.getString("judge") != null ? d.getString("judge") : "-";
                            String hearingDate = d.getString("hearing_date") != null ? d.getString("hearing_date") : "Not Scheduled";
                            String status = d.getString("status");
                            
                            if (status == null) status = "Pending";
                            
                            String badgeClass = status.equals("Closed") ? "bg-success" : "bg-warning text-dark";
                    %>
                    <tr>
                        <td class="fw-bold"><%= title %></td>
                        <td><%= client %></td>
                        <td><%= advocate %></td>
                        <td><%= judge %></td>
                        <td class="text-muted"><i class="fa-regular fa-calendar me-2"></i><%= hearingDate %></td>
                        <td><span class="badge <%= badgeClass %>"><%= status %></span></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
<script>
    $(document).ready(function() {
        $('#casesTable').DataTable();
    });
</script>
</body>
</html>