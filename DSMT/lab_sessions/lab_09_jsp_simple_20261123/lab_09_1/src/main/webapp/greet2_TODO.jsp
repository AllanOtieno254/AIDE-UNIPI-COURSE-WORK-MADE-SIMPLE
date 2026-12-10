
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>




<% String message = "Hello";

String clientName = request.getParameter("name");
if (clientName != null) {
    clientName = clientName.trim();
}
if (clientName == null || clientName == "") {
    clientName = "Anonymous";
}
List<String> namesList = (List<String>)session.getAttribute("nameslist");
if (namesList == null) {
    namesList= new ArrayList<String>();
    session.setAttribute("nameslist", namesList);
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>Web page to say hello to the client</title>
</head>
<body>

<h1>Greeting page</h1>
<h2> <%=message%> <%=clientName%>!</h2>

<% if (!namesList.contains(clientName) ) {
    if (!namesList.isEmpty() ) { %>
        <p>Gotcha! You've never used this name before!<p>
        <p>It seems you previously named yourself as:</p>
            <ul>
                <% for (String name : namesList) { %>
                <li> <%= name %> </li>
                <% } %>
            </ul>
        <% }
    namesList.add(clientName);
} %>

<p>Go back to the <a href="index.jsp">HOME PAGE</a></p>

</body>
</html>
