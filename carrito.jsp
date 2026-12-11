<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@include file="conexion.jsp"%>
<%
    Map<Integer, Integer> carrito = obtenerCarrito(session);
    String accion = request.getParameter("accion");
    String errorBD = (String) request.getAttribute("errorConexionBD");

    if ("POST".equalsIgnoreCase(request.getMethod()) && accion != null && conexion != null) {
        try {
            if ("agregar".equals(accion)) {
                int idProd = Integer.parseInt(request.getParameter("id_producto"));
                int cant = 1;
                try { cant = Math.max(1, Integer.parseInt(request.getParameter("cantidad"))); } catch (Exception ignored) {}

                PreparedStatement psCheck = conexion.prepareStatement(
                    "SELECT nombre, stock FROM productos WHERE id_producto = ?"
                );
                psCheck.setInt(1, idProd);
                ResultSet rsCheck = psCheck.executeQuery();
                if (rsCheck.next()) {
                    String nom = rsCheck.getString("nombre");
                    int stockDisp = rsCheck.getInt("stock");
                    int actualEnCarrito = carrito.containsKey(idProd) ? carrito.get(idProd) : 0;
                    if (stockDisp <= 0) {
                        session.setAttribute("flashError", "El producto \"" + nom + "\" está agotado.");
                    } else if (actualEnCarrito + cant > stockDisp) {
                        carrito.put(idProd, stockDisp);
                        session.setAttribute("flashWarning", "Se ajustó \"" + nom + "\" al máximo disponible en inventario (" + stockDisp + ").");
                    } else {
                        carrito.put(idProd, actualEnCarrito + cant);
                        session.setAttribute("flashSuccess", "\"" + nom + "\" se agregó a tu carrito EcoPaso.");
                    }
                }
                rsCheck.close();
                psCheck.close();

                String origen = request.getParameter("origen");
                String cat = request.getParameter("categoria");
                conexion.close();
                if ("index".equals(origen)) {
                    if (cat != null && !cat.isEmpty() && !"todas".equals(cat)) {
                        response.sendRedirect("index.html?categoria=" + java.net.URLEncoder.encode(cat, "UTF-8") + "#catalogo");
                    } else {
                        response.sendRedirect("index.html#catalogo");
                    }
                } else if ("principal".equals(origen)) {
                    if (cat != null && !cat.isEmpty() && !"todas".equals(cat)) {
                        response.sendRedirect("principal.jsp?categoria=" + java.net.URLEncoder.encode(cat, "UTF-8") + "#catalogo");
                    } else {
                        response.sendRedirect("principal.jsp#catalogo");
                    }
                } else {
                    response.sendRedirect("carrito.jsp");
                }
                return;
            } else if ("actualizar".equals(accion)) {
                int idProd = Integer.parseInt(request.getParameter("id_producto"));
                int cant = Integer.parseInt(request.getParameter("cantidad"));
                if (cant <= 0) {
                    carrito.remove(idProd);
                    session.setAttribute("flashSuccess", "Producto eliminado del carrito.");
                } else {
                    PreparedStatement psCheck = conexion.prepareStatement("SELECT stock, nombre FROM productos WHERE id_producto = ?");
                    psCheck.setInt(1, idProd);
                    ResultSet rsCheck = psCheck.executeQuery();
                    if (rsCheck.next()) {
                        int stockDisp = rsCheck.getInt("stock");
                        String nom = rsCheck.getString("nombre");
                        if (stockDisp <= 0) {
                            carrito.remove(idProd);
                            session.setAttribute("flashError", "\"" + nom + "\" se agotó y fue retirado del carrito.");
                        } else if (cant > stockDisp) {
                            carrito.put(idProd, stockDisp);
                            session.setAttribute("flashWarning", "Solo hay " + stockDisp + " unidades disponibles de \"" + nom + "\".");
                        } else {
                            carrito.put(idProd, cant);
                            session.setAttribute("flashSuccess", "Cantidad actualizada correctamente.");
                        }
                    }
                    rsCheck.close();
                    psCheck.close();
                }
                conexion.close();
                response.sendRedirect("carrito.jsp");
                return;
            } else if ("eliminar".equals(accion)) {
                int idProd = Integer.parseInt(request.getParameter("id_producto"));
                carrito.remove(idProd);
                session.setAttribute("flashSuccess", "Producto eliminado del carrito.");
                conexion.close();
                response.sendRedirect("carrito.jsp");
                return;
            } else if ("vaciar".equals(accion)) {
                carrito.clear();
                session.setAttribute("flashSuccess", "Se vació tu carrito de compras.");
                conexion.close();
                response.sendRedirect("carrito.jsp");
                return;
            } else if ("confirmar".equals(accion)) {
                String clienteNombre = request.getParameter("cliente_nombre");
                String clienteCorreo = request.getParameter("cliente_correo");
                if (clienteNombre == null || clienteNombre.trim().isEmpty() ||
                    clienteCorreo == null || clienteCorreo.trim().isEmpty()) {
                    session.setAttribute("flashError", "Por favor ingresa tu nombre y correo electrónico para completar la compra.");
                    conexion.close();
                    response.sendRedirect("carrito.jsp");
                    return;
                }
                if (carrito.isEmpty()) {
                    session.setAttribute("flashWarning", "Tu carrito está vacío.");
                    conexion.close();
                    response.sendRedirect("carrito.jsp");
                    return;
                }

                conexion.setAutoCommit(false);
                try {
                    double totalPedido = 0.0;
                    StringBuilder resumen = new StringBuilder();

                    for (Map.Entry<Integer, Integer> entry : carrito.entrySet()) {
                        int idProd = entry.getKey();
                        int qty = entry.getValue();

                        PreparedStatement psLock = conexion.prepareStatement(
                            "SELECT nombre, precio, stock FROM productos WHERE id_producto = ? FOR UPDATE"
                        );
                        psLock.setInt(1, idProd);
                        ResultSet rsLock = psLock.executeQuery();
                        if (!rsLock.next()) {
                            rsLock.close();
                            psLock.close();
                            throw new Exception("Uno de los productos ya no existe.");
                        }
                        String nom = rsLock.getString("nombre");
                        double precioUnit = rsLock.getDouble("precio");
                        int stockActual = rsLock.getInt("stock");
                        rsLock.close();
                        psLock.close();

                        if (qty > stockActual) {
                            throw new Exception("Stock insuficiente para \"" + nom + "\" (disponibles: " + stockActual + ").");
                        }

                        PreparedStatement psUpd = conexion.prepareStatement(
                            "UPDATE productos SET stock = stock - ? WHERE id_producto = ?"
                        );
                        psUpd.setInt(1, qty);
                        psUpd.setInt(2, idProd);
                        psUpd.executeUpdate();
                        psUpd.close();

                        totalPedido += precioUnit * qty;
                        if (resumen.length() > 0) resumen.append(" | ");
                        resumen.append(nom).append(" x").append(qty);
                    }

                    PreparedStatement psIns = conexion.prepareStatement(
                        "INSERT INTO pedidos (cliente_nombre, cliente_correo, total, detalle_productos) VALUES (?, ?, ?, ?)",
                        Statement.RETURN_GENERATED_KEYS
                    );
                    psIns.setString(1, clienteNombre.trim());
                    psIns.setString(2, clienteCorreo.trim());
                    psIns.setDouble(3, totalPedido);
                    psIns.setString(4, resumen.toString());
                    psIns.executeUpdate();
                    ResultSet rsKey = psIns.getGeneratedKeys();
                    int idPedido = 0;
                    if (rsKey.next()) idPedido = rsKey.getInt(1);
                    rsKey.close();
                    psIns.close();

                    conexion.commit();
                    carrito.clear();
                    session.setAttribute("flashSuccess",
                        "Compra confirmada (#" + idPedido + ") por " + formatearPrecio(totalPedido) +
                        ". El inventario se actualizó en tiempo real."
                    );
                } catch (Exception txEx) {
                    conexion.rollback();
                    session.setAttribute("flashError", "No se pudo completar la compra: " + txEx.getMessage());
                } finally {
                    conexion.setAutoCommit(true);
                }
                conexion.close();
                response.sendRedirect("carrito.jsp");
                return;
            }
        } catch (Exception ex) {
            session.setAttribute("flashError", "Error al procesar la acción del carrito: " + ex.getMessage());
            if (conexion != null) { try { conexion.close(); } catch (Exception ignored) {} }
            response.sendRedirect("carrito.jsp");
            return;
        }
    }

    String msgOk = (String) session.getAttribute("flashSuccess");
    String msgWarn = (String) session.getAttribute("flashWarning");
    String msgErr = (String) session.getAttribute("flashError");
    session.removeAttribute("flashSuccess");
    session.removeAttribute("flashWarning");
    session.removeAttribute("flashError");

    List<Map<String, Object>> itemsCarrito = new ArrayList<Map<String, Object>>();
    double granTotal = 0.0;

    if (conexion != null) {
        try {
            if (!carrito.isEmpty()) {
                PreparedStatement psItem = conexion.prepareStatement(
                    "SELECT id_producto, nombre, precio, stock, imagen FROM productos WHERE id_producto = ?"
                );
                for (Map.Entry<Integer, Integer> entry : carrito.entrySet()) {
                    psItem.setInt(1, entry.getKey());
                    ResultSet rsItem = psItem.executeQuery();
                    if (rsItem.next()) {
                        int qty = entry.getValue();
                        double precio = rsItem.getDouble("precio");
                        double subtotal = precio * qty;
                        granTotal += subtotal;

                        Map<String, Object> row = new HashMap<String, Object>();
                        row.put("id", Integer.valueOf(rsItem.getInt("id_producto")));
                        row.put("nombre", rsItem.getString("nombre"));
                        row.put("precio", Double.valueOf(precio));
                        row.put("stock", Integer.valueOf(rsItem.getInt("stock")));
                        row.put("imagen", rsItem.getString("imagen"));
                        row.put("cantidad", Integer.valueOf(qty));
                        row.put("subtotal", Double.valueOf(subtotal));
                        itemsCarrito.add(row);
                    }
                    rsItem.close();
                }
                psItem.close();
            }
        } catch (Exception ex) {
            errorBD = "Error al consultar el carrito: " + ex.getMessage();
        } finally {
            try { conexion.close(); } catch (Exception ignored) {}
        }
    }

    request.setAttribute("navActual", "carrito");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Carrito de Compras | EcoPaso</title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>

  <%@include file="includes/header.jsp"%>

  <main class="container">
    <div class="catalog-header">
      <div>
        <h1 class="section-title">Tu Carrito EcoPaso</h1>
        <p class="section-subtitle">Revisa tu selección y confirma tu compra sostenible.</p>
      </div>
      <a class="btn-secondary" href="index.html#catalogo">Seguir comprando</a>
    </div>

    <% if (errorBD != null) { %>
      <div class="alert-banner alert-danger" role="alert"><span><%= escHtml(errorBD) %></span></div>
    <% } %>
    <% if (msgOk != null) { %>
      <div class="alert-banner alert-success" role="status"><span><%= escHtml(msgOk) %></span></div>
    <% } %>
    <% if (msgWarn != null) { %>
      <div class="alert-banner alert-warning" role="status"><span><%= escHtml(msgWarn) %></span></div>
    <% } %>
    <% if (msgErr != null) { %>
      <div class="alert-banner alert-danger" role="alert"><span><%= escHtml(msgErr) %></span></div>
    <% } %>

    <% if (itemsCarrito.isEmpty()) { %>
      <div class="empty-state">
        <h2>Tu carrito está vacío</h2>
        <p>Explora nuestro catálogo de zapatillas ecológicas y agrega tu par favorito.</p>
        <a class="btn-cta" href="index.html#catalogo">Explorar catálogo</a>
      </div>
    <% } else { %>
      <section class="panel-card" aria-label="Resumen de productos en carrito">
        <table class="data-table">
          <thead>
            <tr>
              <th>Producto</th>
              <th>Estado de Stock</th>
              <th>Precio</th>
              <th>Cantidad</th>
              <th>Subtotal</th>
              <th>Acción</th>
            </tr>
          </thead>
          <tbody>
            <% for (Map<String, Object> item : itemsCarrito) {
                 int id = ((Integer) item.get("id")).intValue();
                 String nom = (String) item.get("nombre");
                 String img = (String) item.get("imagen");
                 double precio = ((Double) item.get("precio")).doubleValue();
                 int stock = ((Integer) item.get("stock")).intValue();
                 int qty = ((Integer) item.get("cantidad")).intValue();
                 double subtotal = ((Double) item.get("subtotal")).doubleValue();
            %>
              <tr>
                <td>
                  <div class="inline-form">
                    <img class="thumb-sm" src="<%= escHtml(img) %>" alt="<%= escHtml(nom) %>">
                    <a class="detail-link" href="detalle.jsp?id=<%= id %>"><%= escHtml(nom) %></a>
                  </div>
                </td>
                <td>
                  <div class="stock-badge <%= obtenerClaseEstado(stock) %>"
                       role="status"
                       aria-label="<%= escHtml(obtenerDescripcionAccesibleEstado(stock)) %>">
                    <span class="stock-icon" aria-hidden="true"><%= obtenerIconoEstado(stock) %></span>
                    <span><%= escHtml(obtenerEtiquetaEstado(stock)) %></span>
                  </div>
                </td>
                <td><%= escHtml(formatearPrecio(precio)) %></td>
                <td>
                  <form method="post" action="carrito.jsp" class="inline-form">
                    <input type="hidden" name="accion" value="actualizar">
                    <input type="hidden" name="id_producto" value="<%= id %>">
                    <label class="sr-only" for="qty-<%= id %>">Cantidad de <%= escHtml(nom) %></label>
                    <input id="qty-<%= id %>"
                           type="number"
                           name="cantidad"
                           class="form-input"
                           min="1"
                           max="<%= Math.max(1, stock) %>"
                           value="<%= qty %>">
                    <button type="submit" class="btn-secondary">Actualizar</button>
                  </form>
                </td>
                <td><strong><%= escHtml(formatearPrecio(subtotal)) %></strong></td>
                <td>
                  <form method="post" action="carrito.jsp">
                    <input type="hidden" name="accion" value="eliminar">
                    <input type="hidden" name="id_producto" value="<%= id %>">
                    <button type="submit" class="btn-secondary">Quitar</button>
                  </form>
                </td>
              </tr>
            <% } %>
          </tbody>
        </table>

        <div class="cart-summary">
          <div>
            <p class="section-subtitle">Total a pagar</p>
            <p class="total-highlight"><%= escHtml(formatearPrecio(granTotal)) %></p>
            <p class="product-desc">Al confirmar, el inventario de cada zapatilla se actualiza automáticamente en MySQL.</p>
            <form method="post" action="carrito.jsp" class="buy-form">
              <input type="hidden" name="accion" value="vaciar">
              <button type="submit" class="btn-secondary">Vaciar carrito</button>
            </form>
          </div>

          <form method="post" action="carrito.jsp" class="spec-box">
            <h3>Finalizar Compra</h3>
            <input type="hidden" name="accion" value="confirmar">
            <div class="form-field">
              <label for="cliente_nombre">Nombre completo</label>
              <input id="cliente_nombre" name="cliente_nombre" type="text" class="form-input" placeholder="Ej. Ana López" required>
            </div>
            <div class="form-field">
              <label for="cliente_correo">Correo electrónico</label>
              <input id="cliente_correo" name="cliente_correo" type="email" class="form-input" placeholder="ana@ejemplo.com" required>
            </div>
            <div class="buy-form">
              <button type="submit" class="btn-cta btn-full">Confirmar y Comprar ahora</button>
            </div>
          </form>
        </div>
      </section>
    <% } %>
  </main>

  <%@include file="includes/footer.jsp"%>

</body>
</html>

