<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
<%@include file="conexion.jsp"%>
<%
    response.setContentType("application/json; charset=UTF-8");
    response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");

    String catFiltro = request.getParameter("categoria");
    if (catFiltro == null || catFiltro.trim().isEmpty()) {
        catFiltro = "todas";
    } else {
        catFiltro = catFiltro.trim().toLowerCase();
    }

    int totalCarrito = contarArticulosCarrito(session);
    String flashOk = (String) session.getAttribute("flashSuccess");
    String flashWarn = (String) session.getAttribute("flashWarning");
    String flashErr = (String) session.getAttribute("flashError");
    if ("1".equals(request.getParameter("consumirFlash"))) {
        session.removeAttribute("flashSuccess");
        session.removeAttribute("flashWarning");
        session.removeAttribute("flashError");
    }

    StringBuilder json = new StringBuilder();
    json.append("{");
    json.append("\"totalCarrito\":").append(totalCarrito).append(",");
    json.append("\"categoriaActiva\":\"").append(escJson(catFiltro)).append("\",");
    json.append("\"flashSuccess\":").append(flashOk != null ? "\"" + escJson(flashOk) + "\"" : "null").append(",");
    json.append("\"flashWarning\":").append(flashWarn != null ? "\"" + escJson(flashWarn) + "\"" : "null").append(",");
    json.append("\"flashError\":").append(flashErr != null ? "\"" + escJson(flashErr) + "\"" : "null").append(",");

    String errorBD = (String) request.getAttribute("errorConexionBD");
    if (conexion == null) {
        json.append("\"error\":\"").append(escJson(errorBD != null ? errorBD : "Sin conexión a MySQL")).append("\",");
        json.append("\"hero\":null,\"categorias\":[],\"productos\":[]}");
        out.print(json.toString());
        return;
    }

    PreparedStatement psHero = null;
    ResultSet rsHero = null;
    PreparedStatement psCat = null;
    ResultSet rsCat = null;
    PreparedStatement psProd = null;
    ResultSet rsProd = null;

    try {
        /* 1. Producto Estrella (Hero) */
        psHero = conexion.prepareStatement(
            "SELECT p.id_producto, p.nombre, p.descripcion, p.materiales, p.precio, p.stock, p.imagen, c.nombre AS cat_nombre " +
            "FROM productos p INNER JOIN categorias c ON p.id_categoria = c.id_categoria " +
            "WHERE p.es_estrella = 1 ORDER BY p.id_producto ASC LIMIT 1"
        );
        rsHero = psHero.executeQuery();
        json.append("\"hero\":");
        if (rsHero.next()) {
            int stHero = rsHero.getInt("stock");
            double prHero = rsHero.getDouble("precio");
            json.append("{");
            json.append("\"id\":").append(rsHero.getInt("id_producto")).append(",");
            json.append("\"nombre\":\"").append(escJson(rsHero.getString("nombre"))).append("\",");
            json.append("\"descripcion\":\"").append(escJson(rsHero.getString("descripcion"))).append("\",");
            json.append("\"materiales\":\"").append(escJson(rsHero.getString("materiales"))).append("\",");
            json.append("\"precio\":").append(prHero).append(",");
            json.append("\"precioFormateado\":\"").append(escJson(formatearPrecio(prHero))).append("\",");
            json.append("\"stock\":").append(stHero).append(",");
            json.append("\"agotado\":").append(stHero <= 0).append(",");
            json.append("\"claseEstado\":\"").append(escJson(obtenerClaseEstado(stHero))).append("\",");
            json.append("\"iconoEstado\":\"").append(escJson(obtenerIconoEstado(stHero))).append("\",");
            json.append("\"etiquetaEstado\":\"").append(escJson(obtenerEtiquetaEstado(stHero))).append("\",");
            json.append("\"descAccesible\":\"").append(escJson(obtenerDescripcionAccesibleEstado(stHero))).append("\",");
            json.append("\"imagen\":\"").append(escJson(rsHero.getString("imagen"))).append("\",");
            json.append("\"categoria\":\"").append(escJson(rsHero.getString("cat_nombre"))).append("\"");
            json.append("}");
        } else {
            json.append("null");
        }
        json.append(",");

        /* 2. Categorías */
        psCat = conexion.prepareStatement("SELECT id_categoria, nombre, slug FROM categorias ORDER BY id_categoria ASC");
        rsCat = psCat.executeQuery();
        json.append("\"categorias\":[");
        boolean firstCat = true;
        while (rsCat.next()) {
            if (!firstCat) json.append(",");
            firstCat = false;
            json.append("{");
            json.append("\"id\":").append(rsCat.getInt("id_categoria")).append(",");
            json.append("\"nombre\":\"").append(escJson(rsCat.getString("nombre"))).append("\",");
            json.append("\"slug\":\"").append(escJson(rsCat.getString("slug"))).append("\"");
            json.append("}");
        }
        json.append("],");

        /* 3. Productos destacados */
        String sqlProd =
            "SELECT p.id_producto, p.nombre, p.descripcion, p.precio, p.stock, p.imagen, c.nombre AS cat_nombre, c.slug AS cat_slug " +
            "FROM productos p INNER JOIN categorias c ON p.id_categoria = c.id_categoria ";
        if (!"todas".equals(catFiltro)) {
            sqlProd += "WHERE c.slug = ? ";
        }
        sqlProd += "ORDER BY p.es_estrella DESC, p.id_producto ASC";

        psProd = conexion.prepareStatement(sqlProd);
        if (!"todas".equals(catFiltro)) {
            psProd.setString(1, catFiltro);
        }
        rsProd = psProd.executeQuery();
        json.append("\"productos\":[");
        boolean firstProd = true;
        while (rsProd.next()) {
            if (!firstProd) json.append(",");
            firstProd = false;
            int stProd = rsProd.getInt("stock");
            double prProd = rsProd.getDouble("precio");
            json.append("{");
            json.append("\"id\":").append(rsProd.getInt("id_producto")).append(",");
            json.append("\"nombre\":\"").append(escJson(rsProd.getString("nombre"))).append("\",");
            json.append("\"descripcion\":\"").append(escJson(rsProd.getString("descripcion"))).append("\",");
            json.append("\"precio\":").append(prProd).append(",");
            json.append("\"precioFormateado\":\"").append(escJson(formatearPrecio(prProd))).append("\",");
            json.append("\"stock\":").append(stProd).append(",");
            json.append("\"agotado\":").append(stProd <= 0).append(",");
            json.append("\"claseEstado\":\"").append(escJson(obtenerClaseEstado(stProd))).append("\",");
            json.append("\"iconoEstado\":\"").append(escJson(obtenerIconoEstado(stProd))).append("\",");
            json.append("\"etiquetaEstado\":\"").append(escJson(obtenerEtiquetaEstado(stProd))).append("\",");
            json.append("\"descAccesible\":\"").append(escJson(obtenerDescripcionAccesibleEstado(stProd))).append("\",");
            json.append("\"imagen\":\"").append(escJson(rsProd.getString("imagen"))).append("\",");
            json.append("\"catNombre\":\"").append(escJson(rsProd.getString("cat_nombre"))).append("\",");
            json.append("\"catSlug\":\"").append(escJson(rsProd.getString("cat_slug"))).append("\"");
            json.append("}");
        }
        json.append("],\"error\":null}");
    } catch (Exception ex) {
        json = new StringBuilder();
        json.append("{\"error\":\"").append(escJson(ex.getMessage())).append("\",\"totalCarrito\":").append(totalCarrito).append(",\"hero\":null,\"categorias\":[],\"productos\":[]}");
    } finally {
        if (rsHero != null) { try { rsHero.close(); } catch (Exception ignored) {} }
        if (psHero != null) { try { psHero.close(); } catch (Exception ignored) {} }
        if (rsCat != null) { try { rsCat.close(); } catch (Exception ignored) {} }
        if (psCat != null) { try { psCat.close(); } catch (Exception ignored) {} }
        if (rsProd != null) { try { rsProd.close(); } catch (Exception ignored) {} }
        if (psProd != null) { try { psProd.close(); } catch (Exception ignored) {} }
        if (conexion != null) { try { conexion.close(); } catch (Exception ignored) {} }
    }
    out.print(json.toString());
%>
