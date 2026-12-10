<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Double firstNumber = null;
    Double secondNumber = null;
    Double result = null;
    String error = null;

    try {
        firstNumber = Double.valueOf(request.getParameter("first"));
        secondNumber = Double.valueOf(request.getParameter("second"));

        if (!Double.isFinite(firstNumber) || !Double.isFinite(secondNumber)) {
            throw new NumberFormatException();
        }

        result = firstNumber + secondNumber;
    } catch (NumberFormatException | NullPointerException exception) {
        error = "Please provide two valid finite numbers.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sum result</title>
</head>
<body>
    <h1>Sum result</h1>

    <% if (error != null) { %>
        <p><%= error %></p>
    <% } else { %>
        <p>
            <%= firstNumber %> + <%= secondNumber %>
            = <strong><%= result %></strong>
        </p>
    <% } %>

    <p>
        <a href="<%= response.encodeURL(
                request.getContextPath() + "/dispatcher") %>">
            Return to the home page
        </a>
    </p>
</body>
</html>