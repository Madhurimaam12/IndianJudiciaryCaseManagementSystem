package controller;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.util.Timer;
import java.util.TimerTask;
import java.util.Calendar;
import java.util.Date;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import org.bson.Document;
import dao.MongoConnection;

import com.twilio.Twilio;
import com.twilio.rest.api.v2010.account.Message;
import com.twilio.type.PhoneNumber;

@WebListener
public class NotificationScheduler implements ServletContextListener {

    private Timer timer = null;
    
    // TODO: The user must replace these with their real Twilio credentials
    public static final String ACCOUNT_SID = "AC_YOUR_TWILIO_ACCOUNT_SID";
    public static final String AUTH_TOKEN = "YOUR_TWILIO_AUTH_TOKEN";
    public static final String TWILIO_PHONE_NUMBER = "+1234567890"; // Your Twilio number

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        timer = new Timer(true);
        System.out.println("Starting Twilio SMS Notification Scheduler...");
        
        // Initialize Twilio
        try {
            Twilio.init(ACCOUNT_SID, AUTH_TOKEN);
        } catch (Exception e) {
            System.err.println("Twilio Auth Failed. SMS will not work until valid credentials are provided.");
        }

        // Schedule to run every 24 hours
        long period = 24L * 60L * 60L * 1000L;
        
        timer.scheduleAtFixedRate(new TimerTask() {
            @Override
            public void run() {
                sendHearingReminders();
            }
        }, 0, period); // Starts immediately upon deployment, then every 24 hours
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (timer != null) {
            timer.cancel();
            System.out.println("Stopping Twilio SMS Notification Scheduler...");
        }
    }
    
    private void sendHearingReminders() {
        try {
            System.out.println("Checking for hearings 3 days from now...");
            // Calculate date exactly 3 days from now
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.DAY_OF_YEAR, 3);
            
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            String targetDate = sdf.format(cal.getTime());
            
            MongoDatabase db = MongoConnection.getDatabase();
            MongoCollection<Document> cases = db.getCollection("cases");
            MongoCollection<Document> users = db.getCollection("users");
            
            // Find cases happening on that exact date
            for (Document caseDoc : cases.find(new Document("hearing_date", targetDate))) {
                String title = caseDoc.getString("title");
                
                // Get assigned parties
                String clientName = caseDoc.getString("client");
                String advName = caseDoc.getString("advocate");
                String judgeName = caseDoc.getString("judge");
                
                List<String> userNames = new ArrayList<>();
                if(clientName != null) userNames.add(clientName);
                if(advName != null) userNames.add(advName);
                if(judgeName != null) userNames.add(judgeName);
                
                String smsBody = "Judicial CMS Reminder: You have an upcoming hearing for case '" + title + "' scheduled on " + targetDate + ". Please be prepared.";
                
                // Look up their phone numbers
                for(String name : userNames) {
                    Document user = users.find(new Document("name", name)).first();
                    if(user != null) {
                        String phone = user.getString("phone");
                        if(phone != null && !phone.isEmpty()) {
                            try {
                                Message.creator(
                                    new PhoneNumber(phone), // To
                                    new PhoneNumber(TWILIO_PHONE_NUMBER), // From Twilio
                                    smsBody
                                ).create();
                                System.out.println("SMS sent successfully to " + name + " at " + phone);
                            } catch (Exception ex) {
                                System.err.println("Failed to send SMS to " + name + ": " + ex.getMessage());
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error in notification job: " + e.getMessage());
        }
    }
}
