<%
    String navActual = (String) request.getAttribute("navActual");
    if (navActual == null) navActual = "inicio";
    int totalEnCarrito = contarArticulosCarrito(session);
%>
<header class="site-header">
  <div class="container header-inner">
    <a class="brand-logo" href="index.html" aria-label="EcoPaso Inicio">
      <span class="brand-mark" aria-hidden="true">E</span>
      <span>EcoPaso</span>
    </a>

    <nav class="main-nav" aria-label="Navegación principal">
      <a href="index.html#inicio" class="<%= "inicio".equals(navActual) ? "nav-active" : "" %>">Inicio</a>
      <a href="index.html#catalogo">Catálogo</a>
      <a href="index.html#sostenibilidad">Impacto Eco</a>
      <a href="principal.jsp" class="<%= "catalogo".equals(navActual) ? "nav-active" : "" %>">Catálogo JSP</a>
      <a href="inventario.jsp" class="<%= "inventario".equals(navActual) ? "nav-active" : "" %>">Inventario</a>
    </nav>

    <div class="header-actions">
      <a class="cart-link" href="carrito.jsp" aria-label="Ir al carrito de compras con <%= totalEnCarrito %> productos">
        <span>Carrito</span>
        <span class="cart-count" id="cart-counter"><%= totalEnCarrito %></span>
      </a>
    </div>
  </div>
</header>

