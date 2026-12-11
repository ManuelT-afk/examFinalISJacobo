<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page language="java" import="java.util.*, java.text.NumberFormat, java.util.Locale" %>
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

    /* RF-02 y RF-04: Semántica de color + icono geométrico + etiqueta textual accesible */
    public String obtenerClaseEstado(int stock) {
        if (stock > 5) return "status-available";
        if (stock > 0) return "status-low";
        return "status-out";
    }

    public String obtenerIconoEstado(int stock) {
        if (stock > 5) return "&#10003;";   /* ✓ Disponible */
        if (stock > 0) return "&#9650;";    /* ▲ Pocas unidades */
        return "&#10005;";                  /* ✕ Agotado */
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

    private Map<String, String> crearCategoria(String slug, String nombre) {
        Map<String, String> c = new LinkedHashMap<String, String>();
        c.put("slug", slug);
        c.put("nombre", nombre);
        return c;
    }

    private Map<String, Object> crearProducto(
            int id, String nombre, String descripcion, String descripcionLarga,
            String materiales, double precio, int stock, String imagen,
            boolean esEstrella, String catSlug, String catNombre) {
        Map<String, Object> p = new LinkedHashMap<String, Object>();
        p.put("id", Integer.valueOf(id));
        p.put("nombre", nombre);
        p.put("descripcion", descripcion);
        p.put("descripcionLarga", descripcionLarga);
        p.put("materiales", materiales);
        p.put("precio", Double.valueOf(precio));
        p.put("stock", Integer.valueOf(stock));
        p.put("imagen", imagen);
        p.put("esEstrella", Boolean.valueOf(esEstrella));
        p.put("catSlug", catSlug);
        p.put("catNombre", catNombre);
        return p;
    }

    public List<Map<String, Object>> crearProductosIniciales() {
        List<Map<String, Object>> lista = new ArrayList<Map<String, Object>>();
        lista.add(crearProducto(
            1,
            "EcoPaso Terra Breeze",
            "Zapatillas ultraligeras con malla oceánica 100% reciclada y suela de caucho natural.",
            "Diseñadas para corredores que buscan ligereza y bajo impacto ambiental. Su tejido transpirable aprovecha plásticos recuperados del océano y la mediasuela de espuma bio-EVA ofrece retorno de energía suave en cada zancada.",
            "Malla de plástico oceánico reciclado, caucho natural FSC, plantilla de algas bio-EVA",
            1899.00, 15, "img/terra-breeze.jpg", true, "running", "Running Sostenible"
        ));
        lista.add(crearProducto(
            2,
            "EcoPaso Bosque Alto",
            "Suela de alto agarre en caucho natural y corte reforzado con fibra de cáñamo.",
            "Pensadas para rutas de montaña y terrenos húmedos. Incorporan tacos multidireccionales de caucho virgen de extracción responsable y un refuerzo lateral en lona de cáñamo que resiste la abrasión sin perder flexibilidad.",
            "Fibra de cáñamo orgánico, gamuza vegana reciclada, suela de caucho natural de alta tracción",
            2250.00, 3, "img/bosque-alto.jpg", false, "trail", "Senderismo Eco"
        ));
        lista.add(crearProducto(
            3,
            "EcoPaso Nube Urbana",
            "Plantilla anatómica de corcho y lona de algodón orgánico certificado.",
            "El equilibrio ideal entre frescura diaria y minimalismo natural. Su interior sin costuras abrasivas se adapta al pie desde el primer uso, mientras el corcho natural regula la humedad de manera natural.",
            "Algodón orgánico certificado GOTS, plantilla de corcho portugués, cordones de PET reciclado",
            1590.00, 0, "img/nube-urbana.jpg", false, "casual", "Uso Diario"
        ));
        lista.add(crearProducto(
            4,
            "EcoPaso Brisa Costera",
            "Tejido elástico transpirable azul cielo con amortiguación reactiva de caña de azúcar.",
            "Inspiradas en la brisa marina, combinan un tejido sin costuras que envuelve el pie con suavidad y una entresuela derivada de caña de azúcar que reduce en 45% la huella de carbono frente a espumas convencionales.",
            "Hilo reciclado post-consumo, espuma de caña de azúcar, forro de eucalipto Tencel",
            1980.00, 12, "img/brisa-costera.jpg", false, "running", "Running Sostenible"
        ));
        lista.add(crearProducto(
            5,
            "EcoPaso Sendero Verde",
            "Protección repelente al agua libre de PFC para caminatas largas al aire libre.",
            "Construidas para explorar senderos naturales bajo cualquier clima. Cuentan con tratamiento hidrófugo biodegradable, puntera protectora reciclada y estabilidad en el talón para recorridos prolongados.",
            "Lona reciclada hidrofugada sin PFC, caucho natural vulcanizado, plantilla de lana reciclada",
            2390.00, 2, "img/sendero-verde.jpg", false, "trail", "Senderismo Eco"
        ));
        lista.add(crearProducto(
            6,
            "EcoPaso Paso Libre",
            "Base estable y flexible para entrenamiento funcional con suela moteada reciclada.",
            "Su geometría plana con flexión natural en el antepié brinda control total en ejercicios de fuerza y movilidad, usando retales de caucho recuperado que aportan un acabado moteado único en cada par.",
            "Tejido de bambú y poliéster reciclado, suela de caucho reciclado moteado, pegamentos base agua",
            1740.00, 0, "img/paso-libre.jpg", false, "training", "Entrenamiento"
        ));
        return lista;
    }

    @SuppressWarnings("unchecked")
    public List<Map<String, String>> obtenerCategorias(ServletContext app) {
        synchronized (app) {
            List<Map<String, String>> cats = (List<Map<String, String>>) app.getAttribute("ecopasoCategorias");
            if (cats == null) {
                cats = new ArrayList<Map<String, String>>();
                cats.add(crearCategoria("running", "Running Sostenible"));
                cats.add(crearCategoria("trail", "Senderismo Eco"));
                cats.add(crearCategoria("casual", "Uso Diario"));
                cats.add(crearCategoria("training", "Entrenamiento"));
                app.setAttribute("ecopasoCategorias", cats);
            }
            return cats;
        }
    }

    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> obtenerProductos(ServletContext app) {
        synchronized (app) {
            List<Map<String, Object>> prods = (List<Map<String, Object>>) app.getAttribute("ecopasoProductos");
            if (prods == null) {
                prods = crearProductosIniciales();
                app.setAttribute("ecopasoProductos", prods);
            }
            return prods;
        }
    }

    public void restablecerInventario(ServletContext app) {
        synchronized (app) {
            app.setAttribute("ecopasoProductos", crearProductosIniciales());
        }
    }

    public Map<String, Object> buscarProductoPorId(ServletContext app, int id) {
        for (Map<String, Object> p : obtenerProductos(app)) {
            if (((Integer) p.get("id")).intValue() == id) {
                return p;
            }
        }
        return null;
    }

    public Map<String, Object> obtenerProductoEstrella(ServletContext app) {
        for (Map<String, Object> p : obtenerProductos(app)) {
            if (Boolean.TRUE.equals(p.get("esEstrella"))) {
                return p;
            }
        }
        List<Map<String, Object>> todos = obtenerProductos(app);
        return todos.isEmpty() ? null : todos.get(0);
    }

    public List<Map<String, Object>> filtrarProductosPorCategoria(ServletContext app, String slug) {
        List<Map<String, Object>> resultado = new ArrayList<Map<String, Object>>();
        for (Map<String, Object> p : obtenerProductos(app)) {
            if ("todas".equals(slug) || slug.equals(p.get("catSlug"))) {
                resultado.add(p);
            }
        }
        return resultado;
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
%>

