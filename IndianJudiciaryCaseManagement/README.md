# Indian Judiciary Case Management System

Welcome to our project! We built a modern, easy-to-use website to help manage legal cases. It connects the people involved in a case—the Clients, their Advocates, the Judges, and the Court Clerks—all in one place.

## ✨ What Does It Do?

### 1. Everyone Has Their Own Space
- **Four Ways to Sign Up:** When you create an account, you can choose who you are: a Client, an Advocate, a Judge, or a Clerk.
- **Personalized View:** The website is smart. If you log in as a Client, you will *only* see your own cases. Judges and Advocates will only see the cases they are actively working on. This keeps things private and easy to read. (Clerks, however, can see everything to help manage the court).

### 2. Keeping Track of Cases
- **Adding a Case is Simple:** When a Judge or Clerk adds a new case to the system, they use dropdown menus to select exactly which Client, Advocate, and Judge are involved.
- **Hearing Dates:** Every case includes a specific date for when the next hearing will take place.
- **Easy Search:** If there are a lot of cases, users can easily search, sort, and flip through pages to find the exact case they are looking for.

### 3. Automated Text Message Reminders
- **No More Missed Hearings:** We don't want anyone to forget their court date. 
- **How it Works:** The system automatically checks the calendar every day. If it finds a case that has a hearing exactly 3 days away, it will send an automated text message (SMS) straight to the mobile phones of the Client, Advocate, and Judge involved to remind them!

### 4. It Looks Great!
- **Modern Design:** We didn't want a boring, old-fashioned database. The whole website has a premium "frosted glass" look with a cool, animated, colorful background.
- It’s designed to be clean, professional, and very satisfying to click around.

---

## 🚀 How to Run It on Your Computer

If you want to run this website yourself, here is a simple guide:

**What you need first:**
1. Java (to run the backend code)
2. Apache Tomcat (to host the website)
3. MongoDB (to store all the users and cases)
4. A free Twilio account (if you want the text messages to actually send to your phone)

**Steps to start:**
1. Make sure your MongoDB program is running in the background.
2. If you want to test the text messages, open the file called `NotificationScheduler.java` and paste in your Twilio API keys. (If you don't do this, the website still works perfectly, it just won't be able to send real texts).
3. If you're on Windows, open your terminal (PowerShell) and run the `run.ps1` file. This does all the hard work of building the website and starting the server for you.
4. Open your web browser (like Chrome or Edge) and go to `http://localhost:8080`.
5. Create a new account as a "Client", give it a test phone number, and enjoy!
