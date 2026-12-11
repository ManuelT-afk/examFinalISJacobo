<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="datos.jsp"%>
<%
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        try {
            String accion = request.getParameter("accion");
            if ("restablecer".equals(accion)) {
                restablecerInventario(application);
                session.setAttribute("flashSuccess", "Inventario restablecido a los valores iniciales.");
            } else {
                int idProd = Integer.parseInt(request.getParameter("id_producto"));
                int nuevoStock = Math.max(0, Integer.parseInt(request.getParameter("stock")));
                synchronized (application) {
                    Map<String, Object> prod = buscarProductoPorId(application, idProd);
                    if (prod != null) {
                        prod.put("stock", Integer.valueOf(nuevoStock));
                        session.setAttribute("flashSuccess",
                            "Stock de \"" + prod.get("nombre") + "\" actualizado a " + nuevoStock +
                            " unidades (" + obtenerEtiquetaEstado(nuevoStock) + ")."
                        );
                    }
                }
            }
            response.sendRedirect("inventario.jsp");
            return;
        } catch (Exception ex) {
            session.setAttribute("flashError", "No se pudo actualizar el inventario: " + ex.getMessage());
            response.sendRedirect("inventario.jsp");
            return;
        }
    }

    String msgOk = (String) session.getAttribute("flashSuccess");
    String msgErr = (String) session.getAttribute("flashError");
    session.removeAttribute("flashSuccess");
    session.removeAttribute("flashError");

    List<Map<String, Object>> productos = obtenerProductos(application);
    request.setAttribute("navActual", "inventario");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Gestión de Inventario | EcoPaso</title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>

  <%@include file="includes/header.jsp"%>

  <main class="container">
    <div class="catalog-header">
      <div>
        <h1 class="section-title">Control de Inventario en Tiempo Real</h1>
        <p class="section-subtitle">
          Modifica el stock de cualquier zapatilla para verificar los tres estados visuales y accesibles (Verde &gt; 5, Amarillo/Naranja 1–5, Rojo = 0).
        </p>
      </div>
      <div class="inline-form">
        <form method="post" action="inventario.jsp">
          <input type="hidden" name="accion" value="restablecer">
          <button type="submit" class="btn-secondary">Restablecer stock inicial</button>
        </form>
        <a class="btn-secondary" href="index.html#catalogo">Ver catálogo</a>
      </div>
    </div>

    <% if (msgOk != null) { %>
      <div class="alert-banner alert-success" role="status"><span><%= escHtml(msgOk) %></span></div>
    <% } %>
    <% if (msgErr != null) { %>
      <div class="alert-banner alert-danger" role="alert"><span><%= escHtml(msgErr) %></span></div>
    <% } %>

    <section class="panel-card" aria-label="Tabla de existencias por producto">
      <table class="data-table">
        <thead>
          <tr>
            <th>Zapatilla</th>
            <th>Categoría</th>
            <th>Precio</th>
            <th>Estado Actual (RF-02 / RF-04)</th>
            <th>Unidades</th>
            <th>Actualizar Stock</th>
          </tr>
        </thead>
        <tbody>
          <% for (Map<String, Object> prod : productos) {
               int id = ((Integer) prod.get("id")).intValue();
               String nom = (String) prod.get("nombre");
               String cat = (String) prod.get("catNombre");
               String img = (String) prod.get("imagen");
               double precio = ((Double) prod.get("precio")).doubleValue();
               int stock = ((Integer) prod.get("stock")).intValue();
          %>
            <tr>
              <td>
                <div class="inline-form">
                  <img class="thumb-sm" src="<%= escHtml(img) %>" alt="<%= escHtml(nom) %>">
                  <a class="detail-link" href="detalle.jsp?id=<%= id %>"><%= escHtml(nom) %></a>
                </div>
              </td>
              <td><%= escHtml(cat) %></td>
              <td><%= escHtml(formatearPrecio(precio)) %></td>
              <td>
                <div class="stock-badge <%= obtenerClaseEstado(stock) %>"
                     role="status"
                     aria-label="<%= escHtml(obtenerDescripcionAccesibleEstado(stock)) %>">
                  <span class="stock-icon" aria-hidden="true"><%= obtenerIconoEstado(stock) %></span>
                  <span><%= escHtml(obtenerEtiquetaEstado(stock)) %></span>
                </div>
              </td>
              <td><strong><%= stock %></strong></td>
              <td>
                <form method="post" action="inventario.jsp" class="inline-form">
                  <input type="hidden" name="id_producto" value="<%= id %>">
                  <label class="sr-only" for="stock-<%= id %>">Stock para <%= escHtml(nom) %></label>
                  <input id="stock-<%= id %>"
                         name="stock"
                         type="number"
                         min="0"
                         max="999"
                         class="form-input"
                         value="<%= stock %>"
                         required>
                  <button type="submit" class="btn-cta">Guardar</button>
                </form>
              </td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>
  </main>

  <%@include file="includes/footer.jsp"%>

</body>
</html>
