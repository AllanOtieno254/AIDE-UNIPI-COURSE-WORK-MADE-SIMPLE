package it.unipi.dsmt.lab_08_3;

import java.io.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;

@WebServlet(name = "greetServlet", value = "/greetservlet")
public class Greet extends HttpServlet {
    private String message;

    public void init() {
        message = "Hello ";
    }

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html");

        String clientName = request.getParameter("name");
        if (clientName == null) clientName = "Anonymous";
        PrintWriter out = response.getWriter();
        out.println("<html><body>");
        out.println("<h1>" + message + clientName + "!</h1>");
        out.println("</body></html>");
    }

//    public void destroy() {
//    }
}
