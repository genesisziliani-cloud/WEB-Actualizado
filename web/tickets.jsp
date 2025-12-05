<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*,java.util.HashMap,models.User" %>
<%
    // Verificación de sesión
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    User user = null;
    String clientId = null;
    
    if (session != null) {
        user = (User) session.getAttribute("user");
        clientId = (String) session.getAttribute("clientId");
    }
    
    if (user == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    if (clientId == null) {
        clientId = user.getDni();
        session.setAttribute("clientId", clientId);
    }
    
    List<HashMap<String, String>> tickets = (List<HashMap<String, String>>) request.getAttribute("tickets");
    
    // Calcular contadores
    int asignadoCount = 0, atendidoCount = 0, solucionadoCount = 0, canceladoCount = 0;
    if (tickets != null) {
        for (HashMap<String, String> ticket : tickets) {
            String estado = ticket.get("estado");
            if ("ASIGNADO".equalsIgnoreCase(estado)) asignadoCount++;
            else if ("ATENDIDO".equalsIgnoreCase(estado)) atendidoCount++;
            else if ("SOLUCIONADO".equalsIgnoreCase(estado)) solucionadoCount++;
            else if ("CANCELADO".equalsIgnoreCase(estado)) canceladoCount++;
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mis Tickets - TOP TECH</title>
    <link rel="stylesheet" href="assets/css/style.css"/>
    <style>
        /* ========== ESTILOS BASE (Ya existentes) ========== */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background-color: #d7ebf7;
            color: #333;
            min-height: 100vh;
        }

        .container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            background: #ffffff;
            min-height: 100vh;
        }

        /* ========== HEADER ========== */
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background-color: #0b6fc2;
            color: white;
            padding: 15px 20px;
            flex-wrap: wrap;
            gap: 10px;
        }

        .brand h1 {
            font-size: 1.5rem;
            font-weight: 700;
        }

        .brand p {
            font-size: 0.8rem;
            letter-spacing: 1px;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .btn-logout {
            background: white;
            color: #0b6fc2;
            border: none;
            padding: 8px 14px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
            transition: 0.3s;
        }

        .btn-logout:hover {
            background-color: #e0e0e0;
        }

        /* ========== BIENVENIDA ========== */
        .welcome-section {
            background-color: #cfe7f6;
            text-align: center;
            padding: 20px;
        }

        .welcome-section h2 {
            color: #0b2b60;
            font-size: 1.5rem;
            margin-bottom: 8px;
        }

        /* ========== BUSCADOR (NUEVO) ========== */
        .search-section {
            padding: 20px;
            background: white;
            border-bottom: 2px solid #e0e0e0;
        }

        .search-container {
            max-width: 800px;
            margin: 0 auto;
        }

        .search-box {
            display: flex;
            gap: 10px;
            margin-bottom: 15px;
            flex-wrap: wrap;
        }

        .search-input {
            flex: 1;
            min-width: 200px;
            padding: 12px 15px;
            border: 2px solid #0b6fc2;
            border-radius: 8px;
            font-size: 16px;
        }

        .search-input:focus {
            outline: none;
            border-color: #094e87;
            box-shadow: 0 0 0 3px rgba(11, 111, 194, 0.1);
        }

        .btn-search {
            padding: 12px 25px;
            background: #0b6fc2;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            transition: 0.3s;
        }

        .btn-search:hover {
            background: #094e87;
        }

        .filter-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: center;
        }

        .btn-filter {
            padding: 8px 16px;
            border: 2px solid #0b6fc2;
            background: white;
            color: #0b6fc2;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            transition: 0.3s;
        }

        .btn-filter:hover,
        .btn-filter.active {
            background: #0b6fc2;
            color: white;
        }

        /* ========== ESTADÍSTICAS ========== */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            padding: 20px;
        }

        .stat-card {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            text-align: center;
            transition: 0.3s;
            border: 2px solid transparent;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .stat-card h3 {
            font-size: 1rem;
            margin-bottom: 8px;
            color: #0b2b60;
        }

        .stat-number {
            font-size: 1.5rem;
            font-weight: bold;
            color: #0b6fc2;
        }

        .asignado { border-color: #8dc1ff; }
        .atendido { border-color: #7ed0f9; }
        .solucionado { border-color: #00a86b; }
        .cancelado { border-color: #e74c3c; }

        /* ========== TICKETS ========== */
        .tickets-section {
            padding: 20px;
        }

        .tickets-section h2 {
            text-align: center;
            color: #0b2b60;
            margin-bottom: 20px;
        }

        .ticket {
            background: #f8f9fa;
            border-left: 5px solid #0b6fc2;
            border-radius: 8px;
            margin-bottom: 15px;
            padding: 15px;
            box-shadow: 0 2px 6px rgba(0, 0, 0, 0.05);
            transition: 0.3s;
        }

        .ticket:hover {
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .ticket-header {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            font-size: 0.9rem;
            color: #444;
            margin-bottom: 10px;
        }

        .ticket-id {
            font-weight: bold;
            color: #0b6fc2;
        }

        .ticket-status {
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 0.85rem;
            font-weight: bold;
        }

        .ticket-status.ASIGNADO { background: #e3f2fd; color: #1976d2; }
        .ticket-status.ATENDIDO { background: #fff3e0; color: #f57c00; }
        .ticket-status.SOLUCIONADO { background: #e8f5e9; color: #388e3c; }
        .ticket-status.CANCELADO { background: #ffebee; color: #d32f2f; }

        .ticket-desc {
            margin-bottom: 10px;
            line-height: 1.5;
        }

        .ticket-amount {
            margin-bottom: 10px;
            font-weight: bold;
            font-size: 1.1rem;
            color: #0b6fc2;
        }

        .ticket-actions {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .payment-form-container {
            display: flex;
            gap: 10px;
            align-items: center;
            flex-wrap: wrap;
        }

        .payment-select {
            padding: 10px 12px;
            border: 2px solid #0b6fc2;
            border-radius: 6px;
            background: white;
            font-size: 14px;
            min-width: 180px;
            flex: 1;
        }

        .btn-pay {
            background-color: #2ecc71;
            color: white;
            border: none;
            border-radius: 6px;
            padding: 10px 20px;
            font-size: 14px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }

        .btn-pay:hover {
            background-color: #27ae60;
        }

        .btn-pay:disabled {
            background-color: #95a5a6;
            cursor: not-allowed;
        }

        .btn-download {
            padding: 8px 14px;
            border: none;
            border-radius: 6px;
            background: #555;
            color: white;
            text-decoration: none;
            font-weight: 500;
            transition: 0.3s;
            display: inline-block;
        }

        .btn-download:hover {
            background: #333;
        }

        .no-tickets {
            text-align: center;
            padding: 40px;
            color: #666;
        }

        .no-results {
            text-align: center;
            padding: 40px;
            color: #e74c3c;
            background: #ffebee;
            border-radius: 8px;
            margin: 20px 0;
        }

        /* ========== RESPONSIVE ========== */
        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                text-align: center;
            }

            .brand h1 {
                font-size: 1.2rem;
            }

            .welcome-section h2 {
                font-size: 1.2rem;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .search-box {
                flex-direction: column;
            }

            .search-input {
                min-width: 100%;
            }

            .btn-search {
                width: 100%;
            }

            .ticket-header {
                flex-direction: column;
                gap: 8px;
            }

            .payment-form-container {
                flex-direction: column;
            }

            .payment-select {
                width: 100%;
            }

            .btn-pay {
                width: 100%;
            }
        }

        @media (max-width: 480px) {
            .container {
                margin: 0;
                border-radius: 0;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            .stat-card {
                padding: 12px;
            }

            .tickets-section {
                padding: 15px 10px;
            }

            .ticket {
                padding: 12px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="brand">
                <h1>TOP TECH</h1>
                <p>SERVICIO TÉCNICO</p>
            </div>
            <div class="user-info">
                <span>Usuario: <strong><%= user.getNombre() %> <%= user.getApellido() %></strong></span>
                <form action="logout" method="post">
                    <button type="submit" class="btn-logout">Cerrar sesión</button>
                </form>
            </div>
        </div>

        <div class="welcome-section">
            <h2>Bienvenido(a), <%= user.getNombre() %> <%= user.getApellido() %></h2>
            <p>DNI: <strong><%= clientId %></strong></p>
        </div>

        <!-- BUSCADOR NUEVO -->
        <div class="search-section">
            <div class="search-container">
                <div class="search-box">
                    <input 
                        type="text" 
                        id="searchInput" 
                        class="search-input" 
                        placeholder="🔍 Buscar por código, descripción o equipo..."
                        onkeyup="filtrarTickets()"
                    />
                    <button class="btn-search" onclick="limpiarBusqueda()">Limpiar</button>
                </div>
                <div class="filter-buttons">
                    <button class="btn-filter active" onclick="filtrarPorEstado('TODOS')">Todos (<%= tickets != null ? tickets.size() : 0 %>)</button>
                    <button class="btn-filter" onclick="filtrarPorEstado('ASIGNADO')">Asignado (<%= asignadoCount %>)</button>
                    <button class="btn-filter" onclick="filtrarPorEstado('ATENDIDO')">Atendido (<%= atendidoCount %>)</button>
                    <button class="btn-filter" onclick="filtrarPorEstado('SOLUCIONADO')">Solucionado (<%= solucionadoCount %>)</button>
                    <button class="btn-filter" onclick="filtrarPorEstado('CANCELADO')">Cancelado (<%= canceladoCount %>)</button>
                </div>
            </div>
        </div>

        <div class="stats-grid">
            <div class="stat-card asignado">
                <h3>Asignado</h3>
                <div class="stat-number"><%= asignadoCount %></div>
            </div>
            <div class="stat-card atendido">
                <h3>Atendido</h3>
                <div class="stat-number"><%= atendidoCount %></div>
            </div>
            <div class="stat-card solucionado">
                <h3>Solucionado</h3>
                <div class="stat-number"><%= solucionadoCount %></div>
            </div>
            <div class="stat-card cancelado">
                <h3>Cancelado</h3>
                <div class="stat-number"><%= canceladoCount %></div>
            </div>
        </div>

        <div class="tickets-section">
            <h2>Mis Tickets</h2>
            
            <div id="noResults" class="no-results" style="display:none;">
                ❌ No se encontraron tickets que coincidan con tu búsqueda.
            </div>
            
            <div id="ticketsList">
                <% if (tickets == null || tickets.isEmpty()) { %>
                    <div class="no-tickets">
                        <p>📋 No tienes tickets registrados.</p>
                    </div>
                <% } else {
                    for (HashMap<String, String> t : tickets) { 
                        String estado = t.get("estado");
                        boolean puedePagar = "SOLUCIONADO".equalsIgnoreCase(estado) || "ATENDIDO".equalsIgnoreCase(estado);
                %>
                        <div class="ticket" data-estado="<%= estado %>" data-id="<%= t.get("id") %>" data-descripcion="<%= t.get("descripcion") %>">
                            <div class="ticket-header">
                                <div class="ticket-id">📋 ID: <%= t.get("id") %></div>
                                <div class="ticket-date">📅 <%= t.get("fecha") %></div>
                                <div class="ticket-status <%= estado %>"><%= estado %></div>
                            </div>
                            <div class="ticket-desc"><strong>Descripción:</strong> <%= t.get("descripcion") %></div>
                            <div class="ticket-amount">💰 Monto: S/ <%= t.get("monto") %></div>
                            
                            <div class="ticket-actions">
                                <div class="payment-form-container">
                                    <form action="pay" method="get" style="display:contents">
                                        <input type="hidden" name="ticketId" value="<%= t.get("id") %>"/>
                                        <select name="method" class="payment-select" <%= !puedePagar ? "disabled" : "" %>>
                                            <option value="">Seleccionar método</option>
                                            
                                            <option value="yape">Yape</option>
                                            <option value="card">Tarjeta (Visa/Mastercard)</option>
                                        </select>
                                        <button type="submit" class="btn-pay" <%= !puedePagar ? "disabled" : "" %>>
                                            <%= puedePagar ? "💳 Pagar" : "🔒 No disponible" %>
                                        </button>
                                    </form>
                                </div>
                                
                                <div style="display:flex; gap:10px; flex-wrap:wrap;">
                                    <a class="btn-download" href="boleta?ids=<%= t.get("id") %>&format=html" target="_blank">
                                        📄 Ver Boleta HTML
                                    </a>
                                  
                                </div>
                            </div>
                        </div>
                <%  } } %>
            </div>
        </div>
    </div>
    
    <script>
        let estadoActual = 'TODOS';
        
        function filtrarTickets() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const tickets = document.querySelectorAll('.ticket');
            const noResults = document.getElementById('noResults');
            let visibleCount = 0;
            
            tickets.forEach(ticket => {
                const id = ticket.getAttribute('data-id').toLowerCase();
                const descripcion = ticket.getAttribute('data-descripcion').toLowerCase();
                const estado = ticket.getAttribute('data-estado');
                
                const matchesSearch = id.includes(searchTerm) || descripcion.includes(searchTerm);
                const matchesEstado = estadoActual === 'TODOS' || estado === estadoActual;
                
                if (matchesSearch && matchesEstado) {
                    ticket.style.display = 'block';
                    visibleCount++;
                } else {
                    ticket.style.display = 'none';
                }
            });
            
            noResults.style.display = visibleCount === 0 && tickets.length > 0 ? 'block' : 'none';
        }
        
        function filtrarPorEstado(estado) {
            estadoActual = estado;
            
            // Actualizar botones activos
            document.querySelectorAll('.btn-filter').forEach(btn => {
                btn.classList.remove('active');
            });
            event.target.classList.add('active');
            
            filtrarTickets();
        }
        
        function limpiarBusqueda() {
            document.getElementById('searchInput').value = '';
            estadoActual = 'TODOS';
            document.querySelectorAll('.btn-filter').forEach(btn => {
                btn.classList.remove('active');
            });
            document.querySelector('.btn-filter').classList.add('active');
            filtrarTickets();
        }
        
        // Prevenir cache
        window.onpageshow = function(event) {
            if (event.persisted) {
                window.location.reload();
            }
        };
        
        // Validación de formularios de pago
        document.addEventListener('DOMContentLoaded', function() {
            const paymentForms = document.querySelectorAll('form[action="pay"]');
            
            paymentForms.forEach(form => {
                form.addEventListener('submit', function(e) {
                    const select = this.querySelector('select[name="method"]');
                    if (!select.value) {
                        e.preventDefault();
                        alert('⚠️ Por favor selecciona un método de pago');
                        return false;
                    }
                });
            });
        });
    </script>
</body>
</html>