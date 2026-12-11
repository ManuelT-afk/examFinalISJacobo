<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page language="java" import="java.sql.*, java.util.*, java.text.NumberFormat, java.util.Locale" %>
<%!
    public String escHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public String escJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", "\\r")
                .replace("\n", "\\n")
                .replace("\t", "\\t");
    }

    public String formatearPrecio(double precio) {
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("es", "MX"));
        nf.setMinimumFractionDigits(0);
        nf.setMaximumFractionDigits(2);
        return "$" + nf.format(precio) + " MXN";
    }

    /* RF-02 y RF-04: Semántica de color + etiqueta de texto accesible para daltonismo */
    public String obtenerClaseEstado(int stock) {
        if (stock > 5) return "status-available";
        if (stock > 0) return "status-low";
        return "status-out";
    }

    public String obtenerIconoEstado(int stock) {
        if (stock > 5) return "&#10003;";   /* Checkmark ✓ */
        if (stock > 0) return "&#9650;";    /* Triángulo ▲ */
        return "&#10005;";                  /* Cruz ✕ */
    }

    public String obtenerEtiquetaEstado(int stock) {
        if (stock > 5) return "Disponible";
        if (stock > 0) return "Pocas unidades (" + stock + " disp.)";
        return "Agotado";
    }

    public String obtenerDescripcionAccesibleEstado(int stock) {
        if (stock > 5) return "Disponible: " + stock + " unidades en inventario";
        if (stock > 0) return "Disponible con pocas unidades: solo quedan " + stock;
        return "Agotado: producto sin existencias por el momento";
    }

    @SuppressWarnings("unchecked")
    public Map<Integer, Integer> obtenerCarrito(HttpSession sesion) {
        Map<Integer, Integer> carrito = (Map<Integer, Integer>) sesion.getAttribute("carritoEcoPaso");
        if (carrito == null) {
            carrito = new LinkedHashMap<Integer, Integer>();
            sesion.setAttribute("carritoEcoPaso", carrito);
        }
        return carrito;
    }

    public int contarArticulosCarrito(HttpSession sesion) {
        Map<Integer, Integer> carrito = obtenerCarrito(sesion);
        int total = 0;
        for (Integer qty : carrito.values()) {
            if (qty != null && qty > 0) total += qty;
        }
        return total;
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    response.setHeader("X-Frame-Options", "SAMEORIGIN");
    response.setHeader("X-Content-Type-Options", "nosniff");
    response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");

    Connection conexion = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        conexion = DriverManager.getConnection(
            "jdbc:mysql://localhost:3307/ecopaso_db?useUnicode=true&characterEncoding=UTF-8",
            "root",
            ""
        );
    } catch (Exception dbEx) {
        request.setAttribute("errorConexionBD", dbEx.getMessage());
    }
%>

