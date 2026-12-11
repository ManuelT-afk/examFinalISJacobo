-- ============================================================================
-- Base de datos: ecopaso_db
-- Proyecto: EcoPaso - Catálogo de Calzado Deportivo Sostenible (JSP + MySQL)
-- Cumplimiento: RF-01, RF-02, RF-03, RF-04 y RNF-01..RNF-04
-- ============================================================================

CREATE DATABASE IF NOT EXISTS ecopaso_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ecopaso_db;

DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS categorias;

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    slug VARCHAR(60) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    slug VARCHAR(120) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NOT NULL,
    descripcion_larga TEXT NOT NULL,
    materiales VARCHAR(255) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    imagen VARCHAR(150) NOT NULL,
    es_estrella TINYINT(1) NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    cliente_nombre VARCHAR(120) NOT NULL,
    cliente_correo VARCHAR(150) NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    detalle_productos TEXT NOT NULL,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Categorías iniciales
INSERT INTO categorias (nombre, slug, descripcion) VALUES
('Running Sostenible', 'running', 'Zapatillas ultraligeras con malla reciclada y amortiguación de origen vegetal.'),
('Senderismo Eco', 'trail', 'Tracción de alto agarre en caucho natural y textiles resistentes al aire libre.'),
('Uso Diario', 'casual', 'Comodidad ergonómica con algodón orgánico y plantillas de corcho natural.'),
('Entrenamiento', 'training', 'Estabilidad y transpirabilidad para rutinas en interior y exterior.');

-- Productos iniciales cubriendo los 3 estados de inventario (RF-02 y RF-04):
-- stock > 5  -> Verde ("Disponible")
-- stock 1..5 -> Amarillo/Naranja ("Pocas unidades")
-- stock = 0  -> Rojo ("Agotado")
INSERT INTO productos
(nombre, slug, descripcion, descripcion_larga, materiales, precio, stock, imagen, es_estrella, id_categoria)
VALUES
(
    'EcoPaso Terra Breeze',
    'ecopaso-terra-breeze',
    'Zapatillas ultraligeras con malla oceánica 100% reciclada y suela de caucho natural.',
    'Diseñadas para corredores que buscan ligereza y bajo impacto ambiental. Su tejido transpirable aprovecha plásticos recuperados del océano y la mediasuela de espuma bio-EVA ofrece retorno de energía suave en cada zancada.',
    'Malla de plástico oceánico reciclado, caucho natural FSC, plantilla de algas bio-EVA',
    1899.00,
    15,
    'img/terra-breeze.jpg',
    1,
    1
),
(
    'EcoPaso Bosque Alto',
    'ecopaso-bosque-alto',
    'Suela de alto agarre en caucho natural y corte reforzado con fibra de cáñamo.',
    'Pensadas para rutas de montaña y terrenos húmedos. Incorporan tacos multidireccionales de caucho virgen de extracción responsable y un refuerzo lateral en lona de cáñamo que resiste la abrasión sin perder flexibilidad.',
    'Fibra de cáñamo orgánico, gamuza vegana reciclada, suela de caucho natural de alta tracción',
    2250.00,
    3,
    'img/bosque-alto.jpg',
    0,
    2
),
(
    'EcoPaso Nube Urbana',
    'ecopaso-nube-urbana',
    'Plantilla anatómica de corcho y lona de algodón orgánico certificado.',
    'El equilibrio ideal entre frescura diaria y minimalismo natural. Su interior sin costuras abrasivas se adapta al pie desde el primer uso, mientras el corcho natural regula la humedad de manera natural.',
    'Algodón orgánico certificado GOTS, plantilla de corcho portugués, cordones de PET reciclado',
    1590.00,
    0,
    'img/nube-urbana.jpg',
    0,
    3
),
(
    'EcoPaso Brisa Costera',
    'ecopaso-brisa-costera',
    'Tejido elástico transpirable azul cielo con amortiguación reactiva de caña de azúcar.',
    'Inspiradas en la brisa marina, combinan un tejido sin costuras que envuelve el pie con suavidad y una entresuela derivada de caña de azúcar que reduce en 45% la huella de carbono frente a espumas convencionales.',
    'Hilo reciclado post-consumo, espuma de caña de azúcar, forro de eucalipto Tencel',
    1980.00,
    12,
    'img/brisa-costera.jpg',
    0,
    1
),
(
    'EcoPaso Sendero Verde',
    'ecopaso-sendero-verde',
    'Protección repelente al agua libre de PFC para caminatas largas al aire libre.',
    'Construidas para explorar senderos naturales bajo cualquier clima. Cuentan con tratamiento hidrófugo biodegradable, puntera protectora reciclada y estabilidad en el talón para recorridos prolongados.',
    'Lona reciclada hidrofugada sin PFC, caucho natural vulcanizado, plantilla de lana reciclada',
    2390.00,
    2,
    'img/sendero-verde.jpg',
    0,
    2
),
(
    'EcoPaso Paso Libre',
    'ecopaso-paso-libre',
    'Base estable y flexible para entrenamiento funcional con suela moteada reciclada.',
    'Su geometría plana con flexión natural en el antepié brinda control total en ejercicios de fuerza y movilidad, usando retales de caucho recuperado que aportan un acabado moteado único en cada par.',
    'Tejido de bambú y poliéster reciclado, suela de caucho reciclado moteado, pegamentos base agua',
    1740.00,
    0,
    'img/paso-libre.jpg',
    0,
    4
);

