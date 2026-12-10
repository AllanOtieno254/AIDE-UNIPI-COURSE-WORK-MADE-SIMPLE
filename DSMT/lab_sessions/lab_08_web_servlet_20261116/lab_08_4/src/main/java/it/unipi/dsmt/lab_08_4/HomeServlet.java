package it.unipi.dsmt.lab_08_4;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.LinkedList;

@WebServlet(name = "homeServlet", value = "")
public class HomeServlet extends HttpServlet {
    private String actionTarget;

    public void init() { actionTarget = "greet";} //the target page for the html form ("action")

    // method "service" supports both GET and POST requests
    public void service(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html");

        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html lang=\"en\">");
        out.println("<head>");
        out.println("<meta charset=\"UTF-8\">");
        out.println("<title>Home page for name input</title>");
        out.println("</head>");
        out.println("<body>");
        out.println("<h1>Home page</h1>");

        HttpSession session = request.getSession(false);
        if( request.getParameter("invalidate")!=null && session  != null ) {
            session.invalidate();
        }

        if( session  == null ) {
            out.println("<p>Never met you before - in this session!</p>");
        }
        else {

            LinkedList<String> namesList = (LinkedList<String>)session.getAttribute("nameslist");
            out.println("<p>Hi " + namesList.getLast() +
                    ". Nice to see you here once more - in this session!</p>");
        }

        out.println("<h2>Enter your name</h2>");

        out.println("<form action=\""+actionTarget+"\" method=\"post\">");
        out.println("<label for=\"name\">Name:</label>");
        out.println("<input type=\"text\" id=\"name\" name=\"name\" >");
        out.println("<button type=\"submit\">Submit</button>");
        out.println("</form><br>");

        out.println("<form action=\"\" method=\"post\">");
        out.println("<button type=\"submit\" name =\"invalidate\" value =\"true\">Click here to invalidate the session</button>");
        out.println("</form>");
        out.println("</body>");
        out.println("</html>");
    }

    public void destroy() {
    }
}