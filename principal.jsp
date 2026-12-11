<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="datos.jsp"%>
<%
    String catFiltro = request.getParameter("categoria");
    if (catFiltro == null || catFiltro.trim().isEmpty()) {
        catFiltro = "todas";
    } else {
        catFiltro = catFiltro.trim().toLowerCase();
    }

    String msgOk = (String) session.getAttribute("flashSuccess");
    String msgWarn = (String) session.getAttribute("flashWarning");
    String msgErr = (String) session.getAttribute("flashError");
    session.removeAttribute("flashSuccess");
    session.removeAttribute("flashWarning");
    session.removeAttribute("flashError");

    Map<String, Object> hero = obtenerProductoEstrella(application);
    List<Map<String, String>> categorias = obtenerCategorias(application);
    List<Map<String, Object>> productos = filtrarProductosPorCategoria(application, catFiltro);

    request.setAttribute("navActual", "catalogo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>EcoPaso | Catálogo JSP</title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>

  <%@include file="includes/header.jsp"%>

  <main>
    <div class="container">
      <% if (msgOk != null) { %>
        <div class="alert-banner alert-success" role="status">
          <span><%= escHtml(msgOk) %></span>
          <a class="detail-link" href="carrito.jsp">Ver carrito</a>
        </div>
      <% } %>
      <% if (msgWarn != null) { %>
        <div class="alert-banner alert-warning" role="status">
          <span><%= escHtml(msgWarn) %></span>
        </div>
      <% } %>
      <% if (msgErr != null) { %>
        <div class="alert-banner alert-danger" role="alert">
          <span><%= escHtml(msgErr) %></span>
        </div>
      <% } %>
    </div>

    <!-- RF-01: Banner principal destacado (Hero) para el producto estrella -->
    <% if (hero != null) {
         int heroId = ((Integer) hero.get("id")).intValue();
         String heroNombre = (String) hero.get("nombre");
         String heroDesc = (String) hero.get("descripcion");
         String heroMateriales = (String) hero.get("materiales");
         String heroImagen = (String) hero.get("imagen");
         String heroCategoria = (String) hero.get("catNombre");
         double heroPrecio = ((Double) hero.get("precio")).doubleValue();
         int heroStock = ((Integer) hero.get("stock")).intValue();
         boolean heroAgotado = (heroStock <= 0);
    %>
    <section class="hero-section" id="inicio" aria-label="Producto estrella">
      <div class="container">
        <div class="hero-card">
          <div class="hero-content">
            <span class="hero-eyebrow">Producto Estrella &bull; <%= escHtml(heroCategoria) %></span>
            <h1><%= escHtml(heroNombre) %></h1>
            <p class="hero-desc"><%= escHtml(heroDesc) %></p>

            <!-- RF-02 y RF-04: Semántica de color + etiqueta de texto accesible -->
            <div class="hero-meta-row">
              <div class="stock-badge <%= obtenerClaseEstado(heroStock) %>"
                   role="status"
                   aria-label="<%= escHtml(obtenerDescripcionAccesibleEstado(heroStock)) %>">
                <span class="stock-icon" aria-hidden="true"><%= obtenerIconoEstado(heroStock) %></span>
                <span><%= escHtml(obtenerEtiquetaEstado(heroStock)) %></span>
              </div>
              <span class="hero-price"><%= escHtml(formatearPrecio(heroPrecio)) %></span>
            </div>

            <!-- RF-03: Botón de compra principal destacado (10% acento CTA) -->
            <div class="hero-actions">
              <form method="post" action="carrito.jsp" class="inline-form">
                <input type="hidden" name="accion" value="agregar">
                <input type="hidden" name="id_producto" value="<%= heroId %>">
                <input type="hidden" name="cantidad" value="1">
                <input type="hidden" name="origen" value="principal">
                <button type="submit" class="btn-cta" <%= heroAgotado ? "disabled" : "" %>>
                  <%= heroAgotado ? "Agotado — Sin stock" : "Comprar ahora" %>
                </button>
              </form>
              <a class="btn-secondary" href="detalle.jsp?id=<%= heroId %>">Ver ficha técnica</a>
            </div>
          </div>

          <div class="hero-visual-frame">
            <img src="<%= escHtml(heroImagen) %>" alt="Zapatilla deportiva sostenible <%= escHtml(heroNombre) %>">
            <div class="hero-visual-caption">
              <span>Materiales eco: <%= escHtml(heroMateriales) %></span>
            </div>
          </div>
        </div>
      </div>
    </section>
    <% } %>

    <!-- RF-01: Barra de Categorías y Cuadrícula de Productos Destacados -->
    <section class="container" id="catalogo" aria-label="Catálogo de productos destacados">
      <div class="catalog-header">
        <div>
          <h2 class="section-title">Catálogo de Zapatillas Sostenibles</h2>
          <p class="section-subtitle">
            Mostrando <strong><%= productos.size() %></strong> modelos diseñados con materiales reciclados y caucho natural.
          </p>
        </div>
      </div>

      <div class="categories-bar" role="region" aria-label="Filtro por categorías">
        <div class="category-pills">
          <a href="principal.jsp#catalogo"
             class="cat-pill <%= "todas".equals(catFiltro) ? "active" : "" %>">
            Todas
          </a>
          <% for (Map<String, String> cat : categorias) {
               String slug = cat.get("slug");
               boolean activa = slug.equals(catFiltro);
          %>
            <a href="principal.jsp?categoria=<%= escHtml(slug) %>#catalogo"
               class="cat-pill <%= activa ? "active" : "" %>">
              <%= escHtml(cat.get("nombre")) %>
            </a>
          <% } %>
        </div>

        <!-- Leyenda inclusiva de estados (RF-02 y RF-04) -->
        <div class="legend-strip" aria-label="Leyenda de disponibilidad">
          <span class="stock-badge status-available">
            <span class="stock-icon" aria-hidden="true">&#10003;</span>
            <span>Disponible</span>
          </span>
          <span class="stock-badge status-low">
            <span class="stock-icon" aria-hidden="true">&#9650;</span>
            <span>Pocas unidades</span>
          </span>
          <span class="stock-badge status-out">
            <span class="stock-icon" aria-hidden="true">&#10005;</span>
            <span>Agotado</span>
          </span>
        </div>
      </div>

      <% if (productos.isEmpty()) { %>
        <div class="empty-state">
          <h2>No hay productos en esta categoría</h2>
          <p>Selecciona otra categoría o visualiza todo el catálogo disponible.</p>
          <a class="btn-cta" href="principal.jsp#catalogo">Ver todas las zapatillas</a>
        </div>
      <% } else { %>
        <div class="catalog-grid">
          <% for (Map<String, Object> prod : productos) {
               int idProd = ((Integer) prod.get("id")).intValue();
               String nombre = (String) prod.get("nombre");
               String desc = (String) prod.get("descripcion");
               double precio = ((Double) prod.get("precio")).doubleValue();
               int stock = ((Integer) prod.get("stock")).intValue();
               String imagen = (String) prod.get("imagen");
               String catNombre = (String) prod.get("catNombre");
               boolean agotado = (stock <= 0);
          %>
            <article class="product-card">
              <div class="product-media">
                <span class="product-cat-tag"><%= escHtml(catNombre) %></span>
                <a href="detalle.jsp?id=<%= idProd %>">
                  <img src="<%= escHtml(imagen) %>" alt="Zapatilla <%= escHtml(nombre) %>">
                </a>
              </div>

              <div class="product-body">
                <div>
                  <!-- RF-02 y RF-04: Semántica de color + icono geométrico + texto explícito -->
                  <div class="stock-badge <%= obtenerClaseEstado(stock) %>"
                       role="status"
                       aria-label="<%= escHtml(obtenerDescripcionAccesibleEstado(stock)) %>">
                    <span class="stock-icon" aria-hidden="true"><%= obtenerIconoEstado(stock) %></span>
                    <span><%= escHtml(obtenerEtiquetaEstado(stock)) %></span>
                  </div>

                  <h3 class="product-title">
                    <a href="detalle.jsp?id=<%= idProd %>"><%= escHtml(nombre) %></a>
                  </h3>
                  <p class="product-desc"><%= escHtml(desc) %></p>
                </div>

                <div class="product-footer">
                  <div class="price-row">
                    <span class="product-price"><%= escHtml(formatearPrecio(precio)) %></span>
                    <a class="detail-link" href="detalle.jsp?id=<%= idProd %>">Ver detalle</a>
                  </div>

                  <!-- RF-03: Botón de llamada a la acción claramente diferenciado -->
                  <form method="post" action="carrito.jsp">
                    <input type="hidden" name="accion" value="agregar">
                    <input type="hidden" name="id_producto" value="<%= idProd %>">
                    <input type="hidden" name="cantidad" value="1">
                    <input type="hidden" name="origen" value="principal">
                    <input type="hidden" name="categoria" value="<%= escHtml(catFiltro) %>">
                    <button type="submit"
                            class="btn-cta btn-full"
                            <%= agotado ? "disabled aria-disabled=\"true\"" : "" %>>
                      <%= agotado ? "Agotado — Sin stock" : "Comprar ahora" %>
                    </button>
                  </form>
                </div>
              </div>
            </article>
          <% } %>
        </div>
      <% } %>
    </section>

    <section class="impact-section" id="sostenibilidad" aria-label="Compromiso sostenible y accesibilidad">
      <div class="container">
        <h2 class="section-title">Diseño Natural y Accesible</h2>
        <p class="section-subtitle">Cada par de EcoPaso une materiales de bajo impacto ambiental con una experiencia de compra clara para todas las personas.</p>
        <div class="impact-grid">
          <div class="impact-card">
            <h3>Fibras Recicladas y Caucho Natural</h3>
            <p>Transformamos plásticos recuperados del océano, algodón orgánico certificado y cáñamo en calzado ligero y duradero.</p>
          </div>
          <div class="impact-card">
            <h3>Inclusión Visual Total</h3>
            <p>Todos los estados de inventario combinan semántica de color, símbolos diferenciados y etiquetas claras ("Disponible", "Pocas unidades" y "Agotado").</p>
          </div>
          <div class="impact-card">
            <h3>Contraste Certificado WCAG AA</h3>
            <p>Nuestra interfaz respeta una proporción visual 60-30-10 con paleta natural en azul cielo y verde oliva, garantizando lectura cómoda superior a 4.5:1.</p>
          </div>
        </div>
      </div>
    </section>
  </main>

  <%@include file="includes/footer.jsp"%>

</body>
</html>
