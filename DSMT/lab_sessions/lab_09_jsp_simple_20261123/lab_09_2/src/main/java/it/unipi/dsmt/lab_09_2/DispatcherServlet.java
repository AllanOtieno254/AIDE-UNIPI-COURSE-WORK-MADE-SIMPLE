package it.unipi.dsmt.lab_09_2;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class DispatcherServlet extends HttpServlet {

    @Override
    public void init() {
        // Shared by every client and session.
        synchronized (getServletContext()) {
            if (getServletContext().getAttribute("total") == null) {
                getServletContext().setAttribute("total", 0.0);
                getServletContext().setAttribute("count", 0L);
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        dispatch(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        dispatch(request, response);
    }

    private void dispatch(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String service = request.getParameter("service");
        String destination;

        if ("average".equals(service)) {
            destination = "/average.jsp";
        } else if ("sum".equals(service)) {
            destination = "/sum.jsp";
        } else {
            destination = "/home.jsp";
        }

        RequestDispatcher dispatcher = request.getRequestDispatcher(destination);
        dispatcher.forward(request, response);
    }
}