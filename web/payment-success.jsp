<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String ticketId = request.getParameter("ticketId");
    String method = request.getParameter("method");
    String monto = request.getParameter("monto");
    
    if (ticketId == null) {
        response.sendRedirect("tickets");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pago Exitoso - TOP TECH</title>
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            text-align: center;
            color: white;
        }
        .success-container {
            background: white;
            color: #333;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 15px 35px rgba(0,0,0,0.1);
            max-width: 500px;
        }
        .success-icon {
            font-size: 80px;
            margin-bottom: 20px;
        }
        .btn {
            display: inline-block;
            padding: 12px 30px;
            background: #27ae60;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            margin-top: 20px;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="success-container">
        <div class="success-icon">✅</div>
        <h1>¡Pago Registrado Exitosamente!</h1>
        <p><strong>Ticket ID:</strong> <%= ticketId %></p>
        <p><strong>Método de pago:</strong> <%= method %></p>
        <p><strong>Monto:</strong> S/ <%= monto %></p>
        <p>Tu comprobante ha sido registrado y será verificado por nuestro equipo.</p>
        <a href="tickets" class="btn">Volver a Tickets</a>
    </div>
</body>
</html>