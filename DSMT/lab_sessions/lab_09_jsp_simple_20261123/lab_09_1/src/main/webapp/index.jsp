<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="false" %>

<%@ page import="java.util.List" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Home page for name input</title>
</head>
<body>
<h1>Home page</h1>

<% if( request.getParameter("invalidate")!=null && request.getSession(false)  != null ) {
request.getSession().invalidate();
}
if( request.getSession(false) == null ) {
out.println("<p>Never met you before - in this session!</p>");
}
else {
    try{
        out.println("<p>Hi "+ ((List<String>)request.getSession().getAttribute("nameslist")).getLast()+ ". Nice to see you here once more - in this session!</p>");
    }
    catch (NullPointerException e) {
        out.println("<p> Outch!!! </p>");
    }
}
%>

<h2>Enter your name</h2>

<form action="greet.jsp" method="post">
<label for="name">Name:</label>
<input type="text" id="name" name="name" >
<button type="submit">Submit</button>
</form><br>

<form action="" method="post">
<button type="submit" name ="invalidate" value ="true">Click here to invalidate the session</button>
</form>
</body>
</html>
