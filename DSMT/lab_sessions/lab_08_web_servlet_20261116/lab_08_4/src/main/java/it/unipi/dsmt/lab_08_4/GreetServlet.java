package it.unipi.dsmt.lab_08_4;

import java.io.*;
import java.util.List;
import java.util.LinkedList;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;

@WebServlet(name = "greetServlet", value = "/greet")
public class GreetServlet extends HttpServlet {
    private String message;
    private String homePath;

    public void init() {
        message = "Hello ";
        homePath = "";
    }

    // with the "service" method, both get and post requests are processed the same way
    public void service(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html");

        String clientName = request.getParameter("name");
        if (clientName != null) {
            clientName = clientName.trim();
        }
        if (clientName == null || clientName == "") {
            clientName = "Anonymous";
        }

        HttpSession session = request.getSession(true);
        List<String> namesList = (List<String>)session.getAttribute("nameslist");
        if (namesList == null) {
            namesList= new LinkedList<String>();
            session.setAttribute("nameslist", namesList);
        }

        PrintWriter out = response.getWriter();
        out.println("<!DOCTYPE html>");
        out.println("<html lang=\"en\">");
        out.println("<head>");
        out.println("<meta charset=\"UTF-8\">");
        out.println("<title>Web page to say hello to the client</title>");
        out.println("</head>");
        out.println("<body>");
        out.println("<h1>Greeting page</h1>");
        out.println("<h2>" + message + clientName + "!</h2>");

        if (!namesList.contains(clientName) ) {
            if (!namesList.isEmpty() ) {
                out.println("<p>Gotcha! You've never used this name before!<p>");
                out.println("<p>It seems you previously named yourself as:</p>");
                out.println("<ul>");
                for (String name : namesList) {
                    out.println("<li>"+name+"</li>");
                }
                out.println("</ul>");
            }
            namesList.add(clientName);

        }
        out.println("<p>Go back to the <a href=\""+request.getContextPath()+"/"+homePath+"\">HOME PAGE</a></p>");
        out.println("</body></html>");
    }

    public void destroy() {
    }
}
