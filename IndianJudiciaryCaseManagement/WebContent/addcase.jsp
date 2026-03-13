<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mongodb.client.*, org.bson.Document, dao.MongoConnection, java.util.*" %>
<%
    // Connect to Mongo and fetch users by role
    MongoDatabase db = MongoConnection.getDatabase();
    MongoCollection<Document> usersCollection = db.getCollection("users");
    
    List<String> clients = new ArrayList<>();
    List<String> advocates = new ArrayList<>();
    List<String> judges = new ArrayList<>();
    
    for(Document user : usersCollection.find()) {
        String role = user.getString("role");
        String name = user.getString("name");
        if(role != null && name != null) {
            if(role.equals("Client")) clients.add(name);
            else if(role.equals("Advocate")) advocates.add(name);
            else if(role.equals("Judge")) judges.add(name);
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Add Case - Judicial CMS</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="style.css">
    <style>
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
                <li class="nav-item"><a class="nav-link" href="dashboard.jsp">Dashboard</a></li>
                <li class="nav-item"><a class="nav-link" href="cases.jsp">All Cases</a></li>
                <li class="nav-item"><a class="nav-link active" href="addcase.html">Add Case</a></li>
            </ul>
        </div>
    </div>
</nav>

<div class="container main-container mb-5">
    <div class="row justify-content-center">
        <div class="col-md-8">
            <div class="glass-card p-5">
                <h3 class="mb-4 fw-bold text-primary-dark border-bottom pb-3">File a New Case</h3>
                
                <form action="addcase" method="post">
                    <div class="mb-3">
                        <label class="form-label fw-bold text-muted">Case Title</label>
                        <input type="text" name="title" class="form-control" placeholder="E.g. Property Dispute 102" required autofocus>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label fw-bold text-muted">Case Description</label>
                        <textarea name="description" class="form-control" rows="4" placeholder="Brief summary of the case..." required></textarea>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label text-muted">Assign Client</label>
                            <select name="client" class="form-select" required>
                                <option value="" disabled selected>Select Client...</option>
                                <% for(String client : clients) { %>
                                    <option value="<%= client %>"><%= client %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label text-muted">Assign Advocate</label>
                            <select name="advocate" class="form-select" required>
                                <option value="" disabled selected>Select Advocate...</option>
                                <% for(String advocate : advocates) { %>
                                    <option value="<%= advocate %>"><%= advocate %></option>
                                <% } %>
                            </select>
                        </div>
                    </div>
                    
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label text-muted">Assign Judge</label>
                            <select name="judge" class="form-select" required>
                                <option value="" disabled selected>Select Judge...</option>
                                <% for(String judge : judges) { %>
                                    <option value="<%= judge %>"><%= judge %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label text-muted">Hearing Date</label>
                            <input type="date" name="hearing_date" class="form-control" required>
                        </div>
                    </div>
                    
                    <div class="mb-4">
                        <label class="form-label text-muted">Initial Status</label>
                        <select name="status" class="form-select">
                            <option value="Pending" selected>Pending</option>
                            <option value="Closed">Closed</option>
                        </select>
                    </div>

                    <div class="d-flex justify-content-end gap-2">
                        <a href="dashboard.jsp" class="btn btn-light">Cancel</a>
                        <button type="submit" class="btn btn-primary px-4 fw-bold">Add Case to System</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

</body>
</html>