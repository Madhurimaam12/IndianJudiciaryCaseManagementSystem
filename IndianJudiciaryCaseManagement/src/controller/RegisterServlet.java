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

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String password = req.getParameter("password");
        String role = req.getParameter("role");

        try {
            MongoDatabase db = MongoConnection.getDatabase();
            MongoCollection<Document> users = db.getCollection("users");

            Document doc = new Document("name", name)
                .append("email", email)
                .append("phone", phone)
                .append("password", password) // Note: In production, password should be hashed
                .append("role", role);

            users.insertOne(doc);
            
            // Redirect to login page on success
            res.sendRedirect("login.html");
        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().println("Error during registration: " + e.getMessage());
        }
    }
}
