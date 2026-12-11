<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="datos.jsp"%>
<%
    int idProducto = 0;
    try {
        idProducto = Integer.parseInt(request.getParameter("id"));
    } catch (Exception ignored) {
        idProducto = 0;
    }

    Map<String, Object> prod = buscarProductoPorId(application, idProducto);
    boolean encontrado = (prod != null);

    request.setAttribute("navActual", "catalogo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= encontrado ? escHtml((String) prod.get("nombre")) + " | EcoPaso" : "Producto no encontrado | EcoPaso" %></title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>

  <%@include file="includes/header.jsp"%>

  <main class="container">
    <% if (!encontrado) { %>
      <div class="empty-state">
        <h2>Producto no encontrado</h2>
        <p>La zapatilla que buscas no existe o el enlace no es válido.</p>
        <a class="btn-cta" href="index.html">Volver al catálogo</a>
      </div>
    <% } else {
         String nombre = (String) prod.get("nombre");
         String descCorta = (String) prod.get("descripcion");
         String descLarga = (String) prod.get("descripcionLarga");
         String materiales = (String) prod.get("materiales");
         String imagen = (String) prod.get("imagen");
         String catNombre = (String) prod.get("catNombre");
         String catSlug = (String) prod.get("catSlug");
         double precio = ((Double) prod.get("precio")).doubleValue();
         int stock = ((Integer) prod.get("stock")).intValue();
         boolean agotado = (stock <= 0);
    %>
      <nav class="breadcrumb" aria-label="Ruta de navegación">
        <a href="index.html">Inicio</a> /
        <a href="index.html?categoria=<%= escHtml(catSlug) %>#catalogo"><%= escHtml(catNombre) %></a> /
        <span><%= escHtml(nombre) %></span>
      </nav>

      <article class="detail-layout">
        <div class="detail-media">
          <img src="<%= escHtml(imagen) %>" alt="Vista detallada de <%= escHtml(nombre) %>">
        </div>

        <div>
          <span class="hero-eyebrow"><%= escHtml(catNombre) %></span>
          <h1 class="section-title"><%= escHtml(nombre) %></h1>
          <p class="section-subtitle"><%= escHtml(descCorta) %></p>

          <!-- RF-02 y RF-04: Semántica de color + etiqueta de texto accesible -->
          <div class="hero-meta-row">
            <div class="stock-badge <%= obtenerClaseEstado(stock) %>"
                 role="status"
                 aria-label="<%= escHtml(obtenerDescripcionAccesibleEstado(stock)) %>">
              <span class="stock-icon" aria-hidden="true"><%= obtenerIconoEstado(stock) %></span>
              <span><%= escHtml(obtenerEtiquetaEstado(stock)) %></span>
            </div>
            <span class="hero-price"><%= escHtml(formatearPrecio(precio)) %></span>
          </div>

          <p class="product-desc"><%= escHtml(descLarga) %></p>

          <div class="spec-box">
            <h3>Materiales Sostenibles</h3>
            <p><%= escHtml(materiales) %></p>
          </div>

          <div class="spec-box">
            <h3>Disponibilidad en Inventario</h3>
            <p>
              <% if (stock > 5) { %>
                <strong>Disponible</strong> — Contamos con <strong><%= stock %></strong> unidades listas para envío inmediato.
              <% } else if (stock > 0) { %>
                <strong>Pocas unidades disponibles</strong> — Solo quedan <strong><%= stock %></strong> pares en existencia.
              <% } else { %>
                <strong>Agotado</strong> — Temporalmente sin existencias. Puedes consultar otros modelos sostenibles.
              <% } %>
            </p>
          </div>

          <!-- RF-03: Botón principal de compra -->
          <form method="post" action="carrito.jsp" class="buy-form">
            <input type="hidden" name="accion" value="agregar">
            <input type="hidden" name="id_producto" value="<%= idProducto %>">
            <input type="hidden" name="origen" value="carrito">

            <% if (!agotado) { %>
              <div class="form-field">
                <label for="cantidad">Cantidad</label>
                <input id="cantidad"
                       name="cantidad"
                       type="number"
                       class="form-input"
                       min="1"
                       max="<%= stock %>"
                       value="1"
                       required>
              </div>
            <% } %>

            <button type="submit"
                    class="btn-cta"
                    <%= agotado ? "disabled aria-disabled=\"true\"" : "" %>>
              <%= agotado ? "Agotado — Sin stock" : "Comprar ahora" %>
            </button>

            <a class="btn-secondary" href="index.html#catalogo">Seguir explorando</a>
          </form>
        </div>
      </article>
    <% } %>
  </main>

  <%@include file="includes/footer.jsp"%>

</body>
</html>
