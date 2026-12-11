<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Error | EcoPaso</title>
  <link rel="stylesheet" href="css/styles.css">
</head>
<body>
  <header class="site-header">
    <div class="container header-inner">
      <a class="brand-logo" href="index.html">
        <span class="brand-mark" aria-hidden="true">E</span>
        <span>EcoPaso</span>
      </a>
    </div>
  </header>

  <main class="container">
    <div class="empty-state">
      <h1>Ocurrió un problema inesperado</h1>
      <p>No fue posible completar la solicitud en este momento. Por favor regresa al inicio del catálogo.</p>
      <a class="btn-cta" href="index.html">Volver a EcoPaso</a>
    </div>
  </main>

  <%@include file="includes/footer.jsp"%>
</body>
</html>

