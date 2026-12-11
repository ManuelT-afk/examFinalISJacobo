<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="conexion.jsp"%>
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

    String errorBD = (String) request.getAttribute("errorConexionBD");

    /* Datos del producto estrella (Hero - RF-01) */
    int heroId = 0;
    String heroNombre = "";
    String heroDesc = "";
    String heroMateriales = "";
    String heroImagen = "";
    String heroCategoria = "";
    double heroPrecio = 0.0;
    int heroStock = 0;
    boolean tieneHero = false;

    List<Map<String, String>> categorias = new ArrayList<Map<String, String>>();
    List<Map<String, Object>> productos = new ArrayList<Map<String, Object>>();

    PreparedStatement psHero = null;
    ResultSet rsHero = null;
    PreparedStatement psCat = null;
    ResultSet rsCat = null;
    PreparedStatement psProd = null;
    ResultSet rsProd = null;

    if (conexion != null) {
        try {
            /* 1. Consultar producto estrella para el Banner Hero */
            psHero = conexion.prepareStatement(
                "SELECT p.id_producto, p.nombre, p.descripcion, p.materiales, p.precio, p.stock, p.imagen, c.nombre AS cat_nombre " +
                "FROM productos p INNER JOIN categorias c ON p.id_categoria = c.id_categoria " +
                "WHERE p.es_estrella = 1 ORDER BY p.id_producto ASC LIMIT 1"
            );
            rsHero = psHero.executeQuery();
            if (rsHero.next()) {
                tieneHero = true;
                heroId = rsHero.getInt("id_producto");
                heroNombre = rsHero.getString("nombre");
                heroDesc = rsHero.getString("descripcion");
                heroMateriales = rsHero.getString("materiales");
                heroPrecio = rsHero.getDouble("precio");
                heroStock = rsHero.getInt("stock");
                heroImagen = rsHero.getString("imagen");
                heroCategoria = rsHero.getString("cat_nombre");
            }

            /* 2. Consultar barra de categorías */
            psCat = conexion.prepareStatement(
                "SELECT id_categoria, nombre, slug FROM categorias ORDER BY id_categoria ASC"
            );
            rsCat = psCat.executeQuery();
            while (rsCat.next()) {
                Map<String, String> c = new HashMap<String, String>();
                c.put("nombre", rsCat.getString("nombre"));
                c.put("slug", rsCat.getString("slug"));
                categorias.add(c);
            }

            /* 3. Consultar productos destacados (filtrados o todos) */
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
            while (rsProd.next()) {
                Map<String, Object> p = new HashMap<String, Object>();
                p.put("id", Integer.valueOf(rsProd.getInt("id_producto")));
                p.put("nombre", rsProd.getString("nombre"));
                p.put("descripcion", rsProd.getString("descripcion"));
                p.put("precio", Double.valueOf(rsProd.getDouble("precio")));
                p.put("stock", Integer.valueOf(rsProd.getInt("stock")));
                p.put("imagen", rsProd.getString("imagen"));
                p.put("catNombre", rsProd.getString("cat_nombre"));
                p.put("catSlug", rsProd.getString("cat_slug"));
                productos.add(p);
            }
        } catch (Exception ex) {
            errorBD = "Error al consultar el catálogo: " + ex.getMessage();
        } finally {
            if (rsHero != null) { try { rsHero.close(); } catch (Exception ignored) {} }
            if (psHero != null) { try { psHero.close(); } catch (Exception ignored) {} }
            if (rsCat != null) { try { rsCat.close(); } catch (Exception ignored) {} }
            if (psCat != null) { try { psCat.close(); } catch (Exception ignored) {} }
            if (rsProd != null) { try { rsProd.close(); } catch (Exception ignored) {} }
            if (psProd != null) { try { psProd.close(); } catch (Exception ignored) {} }
            if (conexion != null) { try { conexion.close(); } catch (Exception ignored) {} }
        }
    }

    request.setAttribute("navActual", "todas".equals(catFiltro) ? "inicio" : "catalogo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>EcoPaso | Calzado Deportivo Sostenible</title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>

  <%@include file="includes/header.jsp"%>

  <main>
    <div class="container">
      <% if (errorBD != null) { %>
        <div class="alert-banner alert-danger" role="alert">
          <span>No se pudo conectar con la base de datos: <%= escHtml(errorBD) %></span>
        </div>
      <% } %>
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
    <% if (tieneHero) {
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
                <input type="hidden" name="origen" value="index">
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
          <a href="index.jsp#catalogo"
             class="cat-pill <%= "todas".equals(catFiltro) ? "active" : "" %>">
            Todas
          </a>
          <% for (Map<String, String> cat : categorias) {
               String slug = cat.get("slug");
               boolean activa = slug.equals(catFiltro);
          %>
            <a href="index.jsp?categoria=<%= escHtml(slug) %>#catalogo"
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
          <a class="btn-cta" href="index.jsp#catalogo">Ver todas las zapatillas</a>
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
                    <input type="hidden" name="origen" value="index">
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

    <!-- Sección informativa de sostenibilidad y accesibilidad -->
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

