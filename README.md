# EcoPaso — Examen Final IS Jacobo

Catálogo web de calzado deportivo sostenible desarrollado en **JSP + MySQL** (Apache Tomcat 9).

## Requerimientos Implementados

### Requerimientos Funcionales (RF)
- **RF-01 (Estructura de Catálogo):** Encabezado de navegación (`includes/header.jsp`), banner Hero del producto estrella, barra de categorías dinámica desde MySQL y cuadrícula de productos destacados (`index.jsp`).
- **RF-02 (Estado de Disponibilidad):** Semántica de color dinámica según existencias en MySQL: Verde (`stock > 5`), Amarillo/Naranja (`1–5`) y Rojo (`0`).
- **RF-03 (Botón de Compra Principal):** Botón Call-to-Action **Comprar ahora** claramente diferenciado en el Hero, cada tarjeta del catálogo y la vista de detalle (`detalle.jsp`), conectado al carrito en sesión (`carrito.jsp`).
- **RF-04 (Inclusión Visual en Estados):** Cada indicador combina color, icono geométrico (`✓`, `▲`, `✕`) y etiqueta de texto accesible (`Disponible`, `Pocas unidades`, `Agotado`) para usuarios con daltonismo.

### Requerimientos No Funcionales (RNF)
- **RNF-01 (Armonía de Color Natural):** Paleta análoga inspirada en la naturaleza (azules claros y verdes oliva).
- **RNF-02 (Proporción Visual 60-30-10):** 60% fondo neutro claro, 30% zonas de contenido/imágenes en azul cielo y verde oliva, 10% acento cálido terracota para los botones de compra.
- **RNF-03 (Legibilidad y Contraste):** Todos los pares de texto/fondo superan el estándar WCAG AA (mínimo `4.5:1`, alcanzando entre `6.21:1` y `16.19:1`).
- **RNF-04 (Variables de Diseño):** Todos los colores se definen exclusivamente como variables globales en `:root` dentro de `css/styles.css` (`--color-primary`, `--color-cta`, `--color-success`, etc.).

## Instalación rápida

1. Importar `ecopaso_db.sql` en MySQL (puerto `3307`, usuario `root` sin contraseña, configurable en `conexion.jsp`).
2. Desplegar la carpeta en `Tomcat 9.0/webapps/examenFinalISJacobo`.
3. Abrir `http://localhost:8085/examenFinalISJacobo/`.
