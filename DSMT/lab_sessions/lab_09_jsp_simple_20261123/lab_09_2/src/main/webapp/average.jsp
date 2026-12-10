<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String input = request.getParameter("number");
    Double receivedNumber = null;
    Double average = null;
    Long numberCount = null;
    String error = null;

    try {
        receivedNumber = Double.valueOf(input);

        if (!Double.isFinite(receivedNumber)) {
            throw new NumberFormatException();
        }

        /*
         * ServletContext attributes are shared by all clients.
         * Synchronization prevents concurrent updates from being lost.
         */
        synchronized (application) {
            double total = (Double) application.getAttribute("total");
            long count = (Long) application.getAttribute("count");

            total += receivedNumber;
            count++;

            application.setAttribute("total", total);
            application.setAttribute("count", count);

            average = total / count;
            numberCount = count;
        }
    } catch (NumberFormatException | NullPointerException exception) {
        error = "Please provide a valid finite number.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Shared average</title>
</head>
<body>
    <h1>Shared average</h1>

    <% if (error != null) { %>
        <p><%= error %></p>
    <% } else { %>
        <p>Received number: <strong><%= receivedNumber %></strong></p>
        <p>Numbers received so far: <strong><%= numberCount %></strong></p>
        <p>Current average: <strong><%= average %></strong></p>
    <% } %>

    <p>
        <a href="<%= response.encodeURL(
                request.getContextPath() + "/dispatcher") %>">
            Return to the home page
        </a>
    </p>
</body>
</html>
