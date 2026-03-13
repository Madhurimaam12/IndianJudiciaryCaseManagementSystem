package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import org.bson.Document;
import dao.MongoConnection;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String username = req.getParameter("username"); // NOTE: Form uses 'username' but DB uses 'email' or 'name'. Assuming email for login based on registration form
        String password = req.getParameter("password");

        try {
            MongoDatabase db = MongoConnection.getDatabase();
            MongoCollection<Document> users = db.getCollection("users");

            Document query = new Document("email", username).append("password", password);
            Document user = users.find(query).first();
            
            // Fallback for username if email wasn't what they entered
            if(user == null) {
                query = new Document("name", username).append("password", password);
                user = users.find(query).first();
            }

            if (user != null) {
                HttpSession session = req.getSession();
                session.setAttribute("user", user.getString("name"));
                session.setAttribute("role", user.getString("role"));
                
                res.sendRedirect("dashboard.jsp");
            } else {
                res.getWriter().println("Invalid username/email or password.");
            }

        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().println("Error during login: " + e.getMessage());
        }
    }
}
