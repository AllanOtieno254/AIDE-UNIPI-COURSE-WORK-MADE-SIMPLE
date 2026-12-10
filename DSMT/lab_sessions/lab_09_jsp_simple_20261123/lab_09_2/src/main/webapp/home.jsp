<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Double service</title>
</head>
<body>
    <h1>Double service</h1>

    <h2>Shared average</h2>

    <form method="post" action="${pageContext.request.contextPath}/dispatcher">
        <input type="hidden" name="service" value="average">

        <label for="averageNumber">Number:</label>
        <input id="averageNumber"
               name="number"
               type="number"
               step="any"
               required>

        <button type="submit">Update average</button>
    </form>

    <h2>Sum of two numbers</h2>

    <form method="post" action="${pageContext.request.contextPath}/dispatcher">
        <input type="hidden" name="service" value="sum">

        <label for="firstNumber">First number:</label>
        <input id="firstNumber"
               name="first"
               type="number"
               step="any"
               required>

        <label for="secondNumber">Second number:</label>
        <input id="secondNumber"
               name="second"
               type="number"
               step="any"
               required>

        <button type="submit">Calculate sum</button>
    </form>
</body>
</html>