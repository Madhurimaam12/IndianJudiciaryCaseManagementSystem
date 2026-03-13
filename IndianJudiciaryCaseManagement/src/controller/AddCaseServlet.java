package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import org.bson.Document;
import dao.MongoConnection;

@WebServlet("/addcase")
public class AddCaseServlet extends HttpServlet{
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String title = req.getParameter("title");
        String description = req.getParameter("description");
        String status = req.getParameter("status");
        String client = req.getParameter("client");
        String advocate = req.getParameter("advocate");
        String judge = req.getParameter("judge");
        String hearingDate = req.getParameter("hearing_date");

        MongoDatabase db = MongoConnection.getDatabase();
        MongoCollection<Document> collection = db.getCollection("cases");

        Document doc = new Document("title", title)
            .append("description", description)
            .append("status", status)
            .append("client", client)
            .append("advocate", advocate)
            .append("judge", judge)
            .append("hearing_date", hearingDate);

        collection.insertOne(doc);
        
        // Redirect back directly so the user sees their new case instantly on the Dashboard
        res.sendRedirect("dashboard.jsp");
    }
}