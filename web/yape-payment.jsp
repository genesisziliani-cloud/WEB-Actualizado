<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %> 
<%@ page import="java.util.*" %>
<%
    java.util.HashMap<String, String> ticket = (java.util.HashMap<String, String>) request.getAttribute("ticket");
    String method = (String) request.getAttribute("method");

    if (ticket == null) {
        response.sendRedirect("tickets");
        return;
    }

    String ticketId = ticket.get("id") != null ? ticket.get("id") : "N/A";
    String monto = ticket.get("monto") != null ? ticket.get("monto") : "0.00";
    String descripcion = ticket.get("descripcion") != null ? ticket.get("descripcion") : "Servicio técnico";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pago con Yape - TOP TECH</title>
    <style>
        /* 🎨 Paleta base */
        :root {
            --celeste: #5dade2;
            --azul: #2e86c1;
            --negro: #1c1c1c;
            --plomo: #d6d6d6;
            --gris-oscuro: #2f2f2f;
            --blanco: #ffffff;
        }

        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, var(--negro), var(--gris-oscuro));
            color: var(--blanco);
            margin: 0;
            padding: 0;
        }

        .container {
            max-width: 750px;
            margin: 40px auto;
            background-color: #1f1f1f;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 0 25px rgba(0, 0, 0, 0.6);
        }

        .header {
            text-align: center;
            margin-bottom: 25px;
        }

        .header h1 {
            color: var(--celeste);
            margin-bottom: 5px;
            font-size: 28px;
            text-shadow: 0 0 8px rgba(90, 173, 226, 0.7);
        }

        .header p {
            color: var(--plomo);
            font-weight: 300;
        }

        .ticket-info {
            background-color: #292929;
            padding: 15px 20px;
            border-left: 4px solid var(--azul);
            border-radius: 8px;
            margin-bottom: 25px;
        }

        .ticket-info p {
            margin: 5px 0;
            color: var(--plomo);
        }

        .qr-section {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            align-items: center;
            justify-content: center;
            text-align: center;
        }

        .qr-code img {
            width: 200px;
            border: 3px solid var(--celeste);
            border-radius: 10px;
            padding: 8px;
            background-color: #fff;
        }

        .payment-details {
            background-color: #222;
            padding: 15px;
            border-radius: 10px;
            border: 1px solid var(--azul);
            color: var(--plomo);
            max-width: 300px;
        }

        .phone-number {
            background-color: var(--azul);
            color: white;
            padding: 8px;
            border-radius: 5px;
            margin: 10px 0;
            font-weight: bold;
            font-size: 16px;
        }

        .concepto {
            margin-top: 10px;
            color: var(--celeste);
        }

        .instructions {
            margin-top: 25px;
            background-color: #232323;
            border-radius: 10px;
            padding: 15px 20px;
        }

        .instructions h3 {
            color: var(--celeste);
        }

        .instructions ol {
            padding-left: 20px;
            text-align: left;
        }

        .instructions li {
            margin: 10px 0;
            color: var(--plomo);
        }

        .form-group {
            margin-top: 25px;
            text-align: left;
        }

        .form-group label {
            color: var(--celeste);
            display: block;
            margin-bottom: 8px;
        }

        .form-group input[type="text"],
        .form-group input[type="file"] {
            width: 100%;
            padding: 12px;
            background: #292929;
            border: 1px solid var(--azul);
            color: var(--plomo);
            border-radius: 5px;
            margin-bottom: 15px;
        }

        .buttons {
            margin-top: 25px;
            text-align: center;
        }

        .btn {
            border: none;
            padding: 12px 25px;
            border-radius: 8px;
            margin: 5px;
            font-size: 16px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s ease;
        }

        .btn-confirm {
            background-color: var(--azul);
            color: white;
        }

        .btn-confirm:hover {
            background-color: var(--celeste);
            transform: scale(1.05);
        }

        .btn-cancel {
            background-color: #555;
            color: white;
        }

        .btn-cancel:hover {
            background-color: #777;
            transform: scale(1.05);
        }

        .required::after {
            content: " *";
            color: #ff6b6b;
        }

        .file-preview {
            margin-top: 10px;
            text-align: center;
        }

        .file-preview img {
            max-width: 200px;
            max-height: 150px;
            border: 2px dashed var(--celeste);
            border-radius: 8px;
            padding: 5px;
        }
    </style>
</head>

<body>
    <div class="container">
        <div class="header">
            <div class="yape-logo" style="font-size:40px;">🧾</div>
            <h1>Pago con Yape</h1>
            <p>TOP TECH - Servicio Técnico</p>
        </div>

        <div class="ticket-info">
            <p><strong>Ticket ID:</strong> <%= ticketId %></p>
            <p><strong>Descripción:</strong> <%= descripcion %></p>
            <p><strong>Monto a pagar:</strong> S/ <%= monto %></p>
        </div>

        <!-- ✅ CORREGIDO: Campos actualizados para coincidir con el servlet -->
        <form action="pay" method="post" enctype="multipart/form-data">
            <input type="hidden" name="ticketId" value="<%= ticketId %>">
            <input type="hidden" name="method" value="<%= method %>">
            <input type="hidden" name="action" value="confirm">
            <input type="hidden" name="monto" value="<%= monto %>">

            <div class="qr-section">
                <div class="qr-code">
                    <img src="assets/images/yape-924045900.png" alt="QR Yape Lesly Esther Matienzo Huamani">
                </div>
                <div class="payment-details">
                    <p><strong>Número Yape para transferencia:</strong></p>
                    <div class="phone-number">📞 924 045 900</div>
                    <p><strong>Nombre:</strong> Lesly Esther Matienzo Huamani</p>
                    <div class="concepto">
                        <strong>Concepto obligatorio:</strong><br>
                        Ticket <%= ticketId %>
                    </div>
                </div>
            </div>

            <div class="instructions">
                <h3>📋 Instrucciones para pagar:</h3>
                <ol>
                    <li><strong>Abre la app de Yape</strong> en tu celular.</li>
                    <li><strong>Escanea el código QR</strong> o busca el número <strong>924 045 900</strong>.</li>
                    <li><strong>Transfiere el monto exacto:</strong> 
                        <strong style="color: #5dade2;">S/ <%= monto %></strong>.
                    </li>
                    <li><strong>Ingresa el concepto:</strong> Ticket <%= ticketId %></li>
                    <li><strong>Confirma la transferencia</strong> y toma screenshot del comprobante.</li>
                </ol>
            </div>

            <!-- ✅ CORREGIDO: Campo para número de operación -->
            <div class="form-group">
                <label for="numeroOperacion" class="required">Número de Operación Yape:</label>
                <input type="text" id="numeroOperacion" name="numeroOperacion" 
                       placeholder="Ej: 123456789 (obligatorio)" required>
                <small style="color: var(--plomo);">Encuéntralo en el comprobante de Yape</small>
            </div>

            <!-- ✅ CORREGIDO: Campo de archivo con nombre correcto -->
            <div class="form-group">
                <label for="comprobante" class="required">Comprobante de Pago Yape:</label>
                <input type="file" id="comprobante" name="comprobante" accept="image/*" required>
                <small style="color: var(--plomo);">Sube la captura del comprobante de Yape (JPG, PNG - Máx. 5MB)</small>
                <div class="file-preview" id="filePreview"></div>
            </div>

            <div class="buttons">
                <button type="submit" class="btn btn-confirm">✅ Confirmar Pago con Yape</button>
                <a href="tickets" class="btn btn-cancel" style="text-decoration: none; display: inline-block;">❌ Cancelar</a>
            </div>
        </form>
    </div>

    <script>
        // ✅ Vista previa de imagen
        document.getElementById('comprobante').addEventListener('change', function(e) {
            const file = e.target.files[0];
            const preview = document.getElementById('filePreview');
            
            if (file) {
                if (file.size > 5 * 1024 * 1024) {
                    alert('El archivo es demasiado grande. Máximo 5MB permitido.');
                    e.target.value = '';
                    preview.innerHTML = '';
                    return;
                }
                
                if (!file.type.match('image.*')) {
                    alert('Por favor selecciona solo archivos de imagen.');
                    e.target.value = '';
                    preview.innerHTML = '';
                    return;
                }
                
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.innerHTML = '<img src="' + e.target.result + '" alt="Vista previa del comprobante">';
                   } 
                reader.readAsDataURL(file);
            } else {
                preview.innerHTML = '';
            }
        });

        // ✅ Validación mejorada del formulario
        document.querySelector('form').addEventListener('submit', function(e) {
            const comprobante = document.getElementById('comprobante');
            const numeroOperacion = document.getElementById('numeroOperacion');
            
            if (!comprobante.files || comprobante.files.length === 0) {
                alert('Por favor sube el comprobante de pago.');
                e.preventDefault();
                return;
            }
            
            if (!numeroOperacion.value.trim()) {
                alert('Por favor ingresa el número de operación de Yape.');
                e.preventDefault();
                return;
            }
            
            const file = comprobante.files[0];
            if (!file.type.match('image.*')) {
                alert('El comprobante debe ser una imagen (JPG, PNG, etc.).');
                e.preventDefault();
                return;
            }
            
            const confirmar = confirm('¿Confirmas que realizaste el pago con Yape y que la información es correcta?');
            if (!confirmar) {
                e.preventDefault();
            }
        });
    </script>
</body>
</html>