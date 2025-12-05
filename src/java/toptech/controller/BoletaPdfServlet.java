package toptech.controller;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.*;
import java.util.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import utils.DBConnection;

// Import específico para evitar ambigüedad
import java.util.List;
import java.util.Map;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Date;

@WebServlet("/boleta-pdf")
public class BoletaPdfServlet extends HttpServlet {
    
    private PdfWriter writer; // Variable de instancia para el writer
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String ticketIds = request.getParameter("ids");
        if (ticketIds == null || ticketIds.isEmpty()) {
            response.sendRedirect("tickets");
            return;
        }
        
        try {
            // Obtener datos de la boleta
            Map<String, Object> boleta = obtenerDatosBoleta(ticketIds);
            
            if (boleta == null) {
                response.sendRedirect("tickets");
                return;
            }
            
            // Configurar respuesta para PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", 
                "attachment; filename=boleta-" + boleta.get("numeroBoleta") + ".pdf");
            
            // Crear documento PDF
            Document document = new Document(PageSize.A4, 20, 20, 50, 30);
            this.writer = PdfWriter.getInstance(document, response.getOutputStream());
            document.open();
            
            // Generar contenido del PDF con diseño idéntico al HTML
            generarPdfContent(document, boleta, request);
            
            document.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                "Error al generar PDF: " + e.getMessage());
        }
    }
    
    private Map<String, Object> obtenerDatosBoleta(String ticketIds) {
        Map<String, Object> boleta = new HashMap<>();
        
        try {
            Connection conn = DBConnection.getConnection();
            
            // Convertir string de IDs a lista para evitar SQL injection
            String[] idsArray = ticketIds.split(",");
            StringBuilder placeholders = new StringBuilder();
            for (int i = 0; i < idsArray.length; i++) {
                if (i > 0) placeholders.append(",");
                placeholders.append("?");
            }
            
            // Consultar por código
            String sql = "SELECT * FROM Tickets WHERE codigo IN (" + placeholders + ")";
            PreparedStatement stmt = conn.prepareStatement(sql);
            
            // Establecer parámetros como STRINGS
            for (int i = 0; i < idsArray.length; i++) {
                stmt.setString(i + 1, idsArray[i].trim());
            }
            
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> detalles = new ArrayList<>();
            double total = 0;
            String cliente = "";
            String dni = "";
            
            while (rs.next()) {
                Map<String, Object> detalle = new HashMap<>();
                detalle.put("codigo", rs.getString("codigo"));
                detalle.put("equipo", rs.getString("equipo"));
                detalle.put("descripcion", rs.getString("descripcion"));
                detalle.put("monto", rs.getDouble("montoReparacion"));
                
                detalles.add(detalle);
                total += rs.getDouble("montoReparacion");
                
                // Tomar datos del cliente del primer registro
                if (cliente.isEmpty()) {
                    cliente = rs.getString("cliente");
                    dni = rs.getString("dni");
                }
            }
            
            boleta.put("numeroBoleta", generarNumeroBoleta());
            boleta.put("fechaEmision", new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new Date()));
            boleta.put("cliente", cliente);
            boleta.put("dniCliente", dni);
            boleta.put("montoTotal", total);
            boleta.put("montoLetras", convertirNumeroATexto(total));
            boleta.put("detalles", detalles);
            
            rs.close();
            stmt.close();
            conn.close();
            
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
        
        return boleta;
    }
    
    private void generarPdfContent(Document document, Map<String, Object> boleta, HttpServletRequest request) 
            throws DocumentException, IOException {
        
        // Configuración de fuentes
        Font fontTitulo = new Font(Font.FontFamily.HELVETICA, 16, Font.BOLD, BaseColor.BLACK);
        Font fontNormal = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
        Font fontNegrita = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, BaseColor.BLACK);
        Font fontPequeño = new Font(Font.FontFamily.HELVETICA, 8, Font.NORMAL, BaseColor.BLACK);
        Font fontEmpresa = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD, BaseColor.BLACK);
        Font fontServicio = new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD, BaseColor.BLACK);
        
        // Agregar logo en esquina superior derecha
        try {
            // Obtener la ruta real del logo en el servidor
            String realPath = request.getServletContext().getRealPath("/assets/images/LOGO.jpg");
            File logoFile = new File(realPath);
            
            if (logoFile.exists()) {
                Image logo = Image.getInstance(realPath);
                logo.scaleToFit(80, 80); // Mismo tamaño que en el HTML
                logo.setAbsolutePosition(500, 750); // Esquina superior derecha
                document.add(logo);
            } else {
                // Si no encuentra el logo, crear un placeholder
                System.out.println("Logo no encontrado en: " + realPath);
                crearPlaceholderLogo(document);
            }
        } catch (Exception e) {
            System.out.println("Error al cargar el logo: " + e.getMessage());
            crearPlaceholderLogo(document);
        }
        
        // Resto del contenido (igual que antes)
        // Encabezado principal - BOLETA ELECTRÓNICA
        Paragraph encabezado = new Paragraph();
        encabezado.setAlignment(Element.ALIGN_CENTER);
        encabezado.add(new Chunk("BOLETA ELECTRÓNICA\n", fontTitulo));
        encabezado.add(new Chunk("RUC: 10737954351\n", fontNormal));
        encabezado.add(new Chunk("N° " + boleta.get("numeroBoleta") + "\n\n", fontNegrita));
        document.add(encabezado);
        
        // Línea separadora
        document.add(new Chunk("\n"));
        Paragraph separador = new Paragraph();
        separador.add(new Chunk("_________________________________________________________"));
        separador.setAlignment(Element.ALIGN_CENTER);
        document.add(separador);
        document.add(new Chunk("\n\n"));
        
        // Nombre de la empresa
        Paragraph empresa = new Paragraph();
        empresa.setAlignment(Element.ALIGN_CENTER);
        empresa.add(new Chunk("TOPTECH\n", fontEmpresa));
        empresa.add(new Chunk("SERVICIO TECNICO\n\n", fontServicio));
        document.add(empresa);
        
        // Línea separadora
        Paragraph separador2 = new Paragraph();
        separador2.add(new Chunk("_________________________________________________________"));
        separador2.setAlignment(Element.ALIGN_CENTER);
        document.add(separador2);
        document.add(new Chunk("\n\n"));
        
        // Información del cliente
        Paragraph clienteInfo = new Paragraph();
        clienteInfo.add(new Chunk("Cliente: ", fontNormal));
        clienteInfo.add(new Chunk(boleta.get("cliente").toString() + "\n", fontNegrita));
        clienteInfo.add(new Chunk("DNI: ", fontNormal));
        clienteInfo.add(new Chunk(boleta.get("dniCliente").toString() + "\n", fontNegrita));
        clienteInfo.add(new Chunk("Tipo de moneda: ", fontNormal));
        clienteInfo.add(new Chunk("SOLES\n\n", fontNegrita));
        document.add(clienteInfo);
        
        // Tabla de detalles
        PdfPTable table = new PdfPTable(3);
        table.setWidthPercentage(100);
        table.setWidths(new float[]{1, 5, 2});
        
        // Encabezados de tabla
        table.addCell(crearCeldaConBorde("Cantidad", fontNegrita, true));
        table.addCell(crearCeldaConBorde("Producto", fontNegrita, true));
        table.addCell(crearCeldaConBorde("Puedo", fontNegrita, true));
        
        // Detalles
        java.util.List<Map<String, Object>> detalles = (java.util.List<Map<String, Object>>) boleta.get("detalles");
        for (Map<String, Object> detalle : detalles) {
            table.addCell(crearCeldaConBorde("1", fontNormal, false));
            
            // Contenido del producto similar al HTML
            Paragraph producto = new Paragraph();
            producto.add(new Chunk("Ticket " + detalle.get("codigo") + "\n", new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD)));
            producto.add(new Chunk("Equipo: " + detalle.get("equipo") + "\n", new Font(Font.FontFamily.HELVETICA, 9, Font.BOLD)));
            
            if (detalle.get("descripcion") != null && !detalle.get("descripcion").toString().trim().isEmpty()) {
                producto.add(new Chunk("Falla reportada: " + detalle.get("descripcion"), 
                    new Font(Font.FontFamily.HELVETICA, 8, Font.ITALIC, new BaseColor(102, 102, 102))));
            }
            
            PdfPCell productoCell = new PdfPCell(producto);
            productoCell.setBorder(PdfPCell.LEFT | PdfPCell.RIGHT | PdfPCell.TOP | PdfPCell.BOTTOM);
            productoCell.setPadding(5);
            table.addCell(productoCell);
            
            table.addCell(crearCeldaConBorde("S/ " + String.format("%.2f", detalle.get("monto")), fontNegrita, false));
        }
        
        // Filas vacías para completar (como en el HTML)
        for (int i = detalles.size(); i < 8; i++) {
            table.addCell(crearCeldaConBorde("", fontNormal, false));
            table.addCell(crearCeldaConBorde("", fontNormal, false));
            table.addCell(crearCeldaConBorde("", fontNormal, false));
        }
        
        document.add(table);
        document.add(new Chunk("\n"));
        
        // Línea separadora
        Paragraph separador3 = new Paragraph();
        separador3.add(new Chunk("_________________________________________________________"));
        separador3.setAlignment(Element.ALIGN_CENTER);
        document.add(separador3);
        document.add(new Chunk("\n\n"));
        
        // Monto en letras
        Paragraph montoLetras = new Paragraph();
        montoLetras.add(new Chunk("SON: " + boleta.get("montoLetras") + "\n\n", 
            new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD)));
        document.add(montoLetras);
        
        // Línea separadora
        Paragraph separador4 = new Paragraph();
        separador4.add(new Chunk("_________________________________________________________"));
        separador4.setAlignment(Element.ALIGN_CENTER);
        document.add(separador4);
        document.add(new Chunk("\n\n"));
        
        // Sección de total
        PdfPTable totalTable = new PdfPTable(2);
        totalTable.setWidthPercentage(100);
        totalTable.setWidths(new float[]{3, 2});
        
        // Lado izquierdo: ¡Gracias por su compra!
        PdfPCell graciasCell = new PdfPCell(new Phrase("¡Gracias por su compra!", 
            new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD)));
        graciasCell.setBorder(PdfPCell.NO_BORDER);
        graciasCell.setHorizontalAlignment(Element.ALIGN_LEFT);
        totalTable.addCell(graciasCell);
        
        // Lado derecho: IMPORTE TOTAL
        PdfPCell totalCell = new PdfPCell();
        totalCell.setBorder(PdfPCell.NO_BORDER);
        totalCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
        
        Paragraph totalParagraph = new Paragraph();
        totalParagraph.setAlignment(Element.ALIGN_RIGHT);
        totalParagraph.add(new Chunk("IMPORTE\n", new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD)));
        totalParagraph.add(new Chunk("TOTAL\n", new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD)));
        totalParagraph.add(new Chunk("S/ " + String.format("%.2f", boleta.get("montoTotal")), 
            new Font(Font.FontFamily.HELVETICA, 16, Font.BOLD)));
        
        totalCell.addElement(totalParagraph);
        totalTable.addCell(totalCell);
        
        document.add(totalTable);
        document.add(new Chunk("\n"));
        
        // Línea separadora
        Paragraph separador5 = new Paragraph();
        separador5.add(new Chunk("_________________________________________________________"));
        separador5.setAlignment(Element.ALIGN_CENTER);
        document.add(separador5);
        document.add(new Chunk("\n\n"));
        
        // Mensaje de agradecimiento centrado
        Paragraph agradecimiento = new Paragraph();
        agradecimiento.setAlignment(Element.ALIGN_CENTER);
        agradecimiento.add(new Chunk("¡Gracias por su compra!\n\n", 
            new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD)));
        document.add(agradecimiento);
        
        // Línea separadora
        Paragraph separador6 = new Paragraph();
        separador6.add(new Chunk("_________________________________________________________"));
        separador6.setAlignment(Element.ALIGN_CENTER);
        document.add(separador6);
        document.add(new Chunk("\n\n"));
        
        // Información de contacto
        Paragraph contacto = new Paragraph();
        contacto.setAlignment(Element.ALIGN_CENTER);
        contacto.add(new Chunk("TOPTECHPERU@GMAIL.COM\n", 
            new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD)));
        contacto.add(new Chunk("906.289.945 - 924.045.900\n\n", 
            new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL)));
        document.add(contacto);
        
        // Nota legal
        Paragraph notaLegal = new Paragraph();
        notaLegal.setAlignment(Element.ALIGN_CENTER);
        notaLegal.add(new Chunk("El documento está impuesto al Gobierno de la Ley Orgánica Jurisdicción nº 30/2009 de la CAMU Elaborar Opusición y poder aplicar los datos que sean RIC o obligaciones clínicas para el contrato a realizar en CAMU Elaborar normativa vigente en Documentación 2022. Comisión de Datos del CPE", 
            new Font(Font.FontFamily.HELVETICA, 6, Font.NORMAL, new BaseColor(102, 102, 102))));
        document.add(notaLegal);
    }
    
    private void crearPlaceholderLogo(Document document) throws DocumentException {
        // Obtener el PdfWriter desde la variable de instancia
        PdfContentByte cb = this.writer.getDirectContent();
        cb.setColorStroke(BaseColor.BLACK);
        cb.setColorFill(BaseColor.LIGHT_GRAY);
        cb.rectangle(500, 750, 80, 80);
        cb.fillStroke();
        
        // Agregar texto "LOGO" en el placeholder
        ColumnText.showTextAligned(cb, Element.ALIGN_CENTER, 
            new Phrase("LOGO", new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD)), 
            540, 790, 0);
    }
    
    private PdfPCell crearCeldaConBorde(String texto, Font font, boolean isHeader) {
        PdfPCell cell = new PdfPCell(new Phrase(texto, font));
        cell.setPadding(5);
        cell.setBorder(PdfPCell.LEFT | PdfPCell.RIGHT | PdfPCell.TOP | PdfPCell.BOTTOM);
        if (isHeader) {
            cell.setBackgroundColor(new BaseColor(240, 240, 240)); // Gris claro como en HTML
        }
        return cell;
    }
    
    private String generarNumeroBoleta() {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMddHHmmss");
        return "EB01-" + sdf.format(new Date());
    }
    
    private String convertirNumeroATexto(double numero) {
        // Conversión básica de número a texto
        int parteEntera = (int) numero;
        int centavos = (int) ((numero - parteEntera) * 100);
        
        String texto = convertirParteEntera(parteEntera) + " Y " + centavos + "/100 SOLES";
        return texto.toUpperCase();
    }
    
    private String convertirParteEntera(int numero) {
        // Conversión básica de números a texto
        String[] unidades = {"", "UN", "DOS", "TRES", "CUATRO", "CINCO", "SEIS", "SIETE", "OCHO", "NUEVE"};
        String[] decenas = {"", "DIEZ", "VEINTE", "TREINTA", "CUARENTA", "CINCUENTA", "SESENTA", "SETENTA", "OCHENTA", "NOVENTA"};
        String[] especiales = {"DIEZ", "ONCE", "DOCE", "TRECE", "CATORCE", "QUINCE", "DIECISÉIS", "DIECISIETE", "DIECIOCHO", "DIECINUEVE"};
        
        if (numero == 0) return "CERO";
        if (numero < 10) return unidades[numero];
        if (numero < 20) return especiales[numero - 10];
        if (numero < 100) {
            int decena = numero / 10;
            int unidad = numero % 10;
            if (unidad == 0) return decenas[decena];
            return decenas[decena] + " Y " + unidades[unidad];
        }
        if (numero < 1000) {
            int centena = numero / 100;
            int resto = numero % 100;
            String textoCentena = (centena == 1) ? "CIEN" : unidades[centena] + "CIENTOS";
            if (resto == 0) return textoCentena;
            return textoCentena + " " + convertirParteEntera(resto);
        }
        if (numero < 1000000) {
            int millar = numero / 1000;
            int resto = numero % 1000;
            String textoMillar = (millar == 1) ? "MIL" : convertirParteEntera(millar) + " MIL";
            if (resto == 0) return textoMillar;
            return textoMillar + " " + convertirParteEntera(resto);
        }
        
        return "NUMERO EN SOLES";
    }
}