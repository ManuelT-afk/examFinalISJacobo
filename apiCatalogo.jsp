<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
<%@include file="datos.jsp"%>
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

    Map<String, Object> hero = obtenerProductoEstrella(application);
    List<Map<String, String>> categorias = obtenerCategorias(application);
    List<Map<String, Object>> productos = filtrarProductosPorCategoria(application, catFiltro);

    StringBuilder json = new StringBuilder();
    json.append("{");
    json.append("\"totalCarrito\":").append(totalCarrito).append(",");
    json.append("\"categoriaActiva\":\"").append(escJson(catFiltro)).append("\",");
    json.append("\"flashSuccess\":").append(flashOk != null ? "\"" + escJson(flashOk) + "\"" : "null").append(",");
    json.append("\"flashWarning\":").append(flashWarn != null ? "\"" + escJson(flashWarn) + "\"" : "null").append(",");
    json.append("\"flashError\":").append(flashErr != null ? "\"" + escJson(flashErr) + "\"" : "null").append(",");

    /* 1. Producto Estrella (Hero) */
    json.append("\"hero\":");
    if (hero != null) {
        int stHero = ((Integer) hero.get("stock")).intValue();
        double prHero = ((Double) hero.get("precio")).doubleValue();
        json.append("{");
        json.append("\"id\":").append(hero.get("id")).append(",");
        json.append("\"nombre\":\"").append(escJson((String) hero.get("nombre"))).append("\",");
        json.append("\"descripcion\":\"").append(escJson((String) hero.get("descripcion"))).append("\",");
        json.append("\"materiales\":\"").append(escJson((String) hero.get("materiales"))).append("\",");
        json.append("\"precio\":").append(prHero).append(",");
        json.append("\"precioFormateado\":\"").append(escJson(formatearPrecio(prHero))).append("\",");
        json.append("\"stock\":").append(stHero).append(",");
        json.append("\"agotado\":").append(stHero <= 0).append(",");
        json.append("\"claseEstado\":\"").append(escJson(obtenerClaseEstado(stHero))).append("\",");
        json.append("\"iconoEstado\":\"").append(escJson(obtenerIconoEstado(stHero))).append("\",");
        json.append("\"etiquetaEstado\":\"").append(escJson(obtenerEtiquetaEstado(stHero))).append("\",");
        json.append("\"descAccesible\":\"").append(escJson(obtenerDescripcionAccesibleEstado(stHero))).append("\",");
        json.append("\"imagen\":\"").append(escJson((String) hero.get("imagen"))).append("\",");
        json.append("\"categoria\":\"").append(escJson((String) hero.get("catNombre"))).append("\"");
        json.append("}");
    } else {
        json.append("null");
    }
    json.append(",");

    /* 2. Categorías */
    json.append("\"categorias\":[");
    for (int i = 0; i < categorias.size(); i++) {
        Map<String, String> c = categorias.get(i);
        if (i > 0) json.append(",");
        json.append("{");
        json.append("\"nombre\":\"").append(escJson(c.get("nombre"))).append("\",");
        json.append("\"slug\":\"").append(escJson(c.get("slug"))).append("\"");
        json.append("}");
    }
    json.append("],");

    /* 3. Productos destacados */
    json.append("\"productos\":[");
    for (int i = 0; i < productos.size(); i++) {
        Map<String, Object> p = productos.get(i);
        if (i > 0) json.append(",");
        int stProd = ((Integer) p.get("stock")).intValue();
        double prProd = ((Double) p.get("precio")).doubleValue();
        json.append("{");
        json.append("\"id\":").append(p.get("id")).append(",");
        json.append("\"nombre\":\"").append(escJson((String) p.get("nombre"))).append("\",");
        json.append("\"descripcion\":\"").append(escJson((String) p.get("descripcion"))).append("\",");
        json.append("\"precio\":").append(prProd).append(",");
        json.append("\"precioFormateado\":\"").append(escJson(formatearPrecio(prProd))).append("\",");
        json.append("\"stock\":").append(stProd).append(",");
        json.append("\"agotado\":").append(stProd <= 0).append(",");
        json.append("\"claseEstado\":\"").append(escJson(obtenerClaseEstado(stProd))).append("\",");
        json.append("\"iconoEstado\":\"").append(escJson(obtenerIconoEstado(stProd))).append("\",");
        json.append("\"etiquetaEstado\":\"").append(escJson(obtenerEtiquetaEstado(stProd))).append("\",");
        json.append("\"descAccesible\":\"").append(escJson(obtenerDescripcionAccesibleEstado(stProd))).append("\",");
        json.append("\"imagen\":\"").append(escJson((String) p.get("imagen"))).append("\",");
        json.append("\"catNombre\":\"").append(escJson((String) p.get("catNombre"))).append("\",");
        json.append("\"catSlug\":\"").append(escJson((String) p.get("catSlug"))).append("\"");
        json.append("}");
    }
    json.append("],\"error\":null}");
    out.print(json.toString());
%>
