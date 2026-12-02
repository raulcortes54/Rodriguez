-- =========================================================
-- Pepito's Store — Base de datos
-- Basada en el diagrama ER (notación Chen): pepitos_store_ER_chen.drawio
--
--   USUARIO  1 ── Realiza ── N  PEDIDO
--   PEDIDO   N ── Contiene ── M PRODUCTO   (tabla detalle_pedido)
--   PRODUCTO N ── Pertenece ── 1 CATEGORIA
--
-- Motor: MySQL 8 / MariaDB (phpMyAdmin)
-- Importar en phpMyAdmin o con:  mysql -u root -p < pepitos_store.sql
-- =========================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET NAMES utf8mb4 */;

CREATE DATABASE IF NOT EXISTS `pepitos_store`
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE `pepitos_store`;

-- ---------------------------------------------------------
-- Tabla `usuario`
-- Igual que la tabla usuario de ShadowNox (kuro.sql):
-- `id` (ID_usuario del diagrama), perfil 'A' = Administrador, 'U' = Usuario
-- clave: se guarda cifrada con generate_password_hash
-- ---------------------------------------------------------
CREATE TABLE `usuario` (
  `id`         int NOT NULL AUTO_INCREMENT,
  `nombre`     varchar(150) NOT NULL,
  `correo`     varchar(150) NOT NULL,
  `clave`      varchar(200) NOT NULL,
  `perfil`     char(1) NOT NULL DEFAULT 'U',
  PRIMARY KEY (`id`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ---------------------------------------------------------
-- Tabla `categoria`
-- ---------------------------------------------------------
CREATE TABLE `categoria` (
  `id_categoria` int NOT NULL AUTO_INCREMENT,
  `nombre`       varchar(100) NOT NULL,
  `descripcion`  text,
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ---------------------------------------------------------
-- Tabla `producto`
-- (Pertenece: N productos → 1 categoría)
-- `imagen` es un campo extra (URL) que no está en el diagrama.
-- ---------------------------------------------------------
CREATE TABLE `producto` (
  `id_producto`  int NOT NULL AUTO_INCREMENT,
  `nombre`       varchar(150) NOT NULL,
  `descripcion`  text,
  `precio`       decimal(10,2) NOT NULL DEFAULT '0.00',
  `stock`        int NOT NULL DEFAULT '0',
  `id_categoria` int NOT NULL,
  `imagen`       varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id_producto`),
  KEY `id_categoria` (`id_categoria`),
  CONSTRAINT `producto_ibfk_1` FOREIGN KEY (`id_categoria`)
    REFERENCES `categoria` (`id_categoria`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ---------------------------------------------------------
-- Tabla `pedido`
-- (Realiza: 1 usuario → N pedidos)
-- ---------------------------------------------------------
CREATE TABLE `pedido` (
  `id_pedido`  int NOT NULL AUTO_INCREMENT,
  `fecha`      datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado`     enum('pendiente','pagado','enviado','entregado','cancelado') NOT NULL DEFAULT 'pendiente',
  `total`      decimal(10,2) NOT NULL DEFAULT '0.00',
  `id_usuario` int NOT NULL,
  PRIMARY KEY (`id_pedido`),
  KEY `id_usuario` (`id_usuario`),
  CONSTRAINT `pedido_ibfk_1` FOREIGN KEY (`id_usuario`)
    REFERENCES `usuario` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ---------------------------------------------------------
-- Tabla `detalle_pedido`
-- (Contiene: relación N:M entre pedido y producto,
--  con sus atributos cantidad y precio_unitario)
-- ---------------------------------------------------------
CREATE TABLE `detalle_pedido` (
  `id_pedido`       int NOT NULL,
  `id_producto`     int NOT NULL,
  `cantidad`        int NOT NULL DEFAULT '1',
  `precio_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_pedido`, `id_producto`),
  KEY `id_producto` (`id_producto`),
  CONSTRAINT `detalle_pedido_ibfk_1` FOREIGN KEY (`id_pedido`)
    REFERENCES `pedido` (`id_pedido`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `detalle_pedido_ibfk_2` FOREIGN KEY (`id_producto`)
    REFERENCES `producto` (`id_producto`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ---------------------------------------------------------
-- Datos iniciales: categorías
-- ---------------------------------------------------------
INSERT INTO `categoria` (`id_categoria`, `nombre`, `descripcion`) VALUES
(1, 'Hombre',     'Ropa deportiva para hombre: playeras, sudaderas y pants.'),
(2, 'Mujer',      'Ropa deportiva para mujer: mallas, tops y chamarras.'),
(3, 'Calzado',    'Tenis para correr, entrenar y uso urbano.'),
(4, 'Accesorios', 'Botellas, guantes, bandas y artículos de entrenamiento.');

-- ---------------------------------------------------------
-- Datos iniciales: productos (los que ya aparecían en el inicio)
-- ---------------------------------------------------------
INSERT INTO `producto` (`id_producto`, `nombre`, `descripcion`, `precio`, `stock`, `id_categoria`, `imagen`) VALUES
(1, 'Urban Runner Pro', 'Amortiguación reactiva para asfalto y pista.', 1649.00, 20, 3, 'Urban_Runner_Pro.jpg'),
(2, 'Training Flex', 'Tela transpirable de secado rápido.', 594.00, 35, 1, 'Training_Flex.jpg'),
(3, 'Street Motion', 'Estilo urbano con suela antiderrapante.', 1329.00, 15, 3, 'Street_Motion.jpg'),
(4, 'Performance Hoodie', 'Abrigo ligero para antes y después de entrenar.', 879.00, 25, 1, 'Performance_Hoodie.jpg'),
(5, 'Active Essential', 'Mallas de compresión para máxima libertad.', 719.00, 30, 2, 'Active_Essential.jpg'),
(6, 'Sport Classic', 'El clásico retornado con materiales actuales.', 1311.00, 4, 3, 'Sport_Classic.jpg'),
(7, 'Kit Training Essentials', 'Guantes, banda y botella para tu rutina diaria.', 459.00, 40, 4, 'Kit_Training_Essentials.jpg'),
(8, 'Runner Azul', 'Runner Azul para entrenamiento y uso deportivo diario.', 938.00, 11, 3, 'Runner_Azul.jpg'),
(9, 'Runner Rojo', 'Runner Rojo para entrenamiento y uso deportivo diario.', 1016.00, 13, 3, 'Runner_Rojo.jpg'),
(10, 'Runner Rosa', 'Runner Rosa para entrenamiento y uso deportivo diario.', 1055.00, 14, 3, 'Runner_Rosa.jpg'),
(11, 'Runner Morado', 'Runner Morado para entrenamiento y uso deportivo diario.', 1094.00, 15, 3, 'Runner_Morado.jpg'),
(12, 'Runner Carbon', 'Runner Carbon para entrenamiento y uso deportivo diario.', 1133.00, 16, 3, 'Runner_Carbon.jpg'),
(13, 'Basket Rojo', 'Basket Rojo para entrenamiento y uso deportivo diario.', 1211.00, 18, 3, 'Basket_Rojo.jpg'),
(14, 'Sport Blanco', 'Sport Blanco para entrenamiento y uso deportivo diario.', 1250.00, 19, 3, 'Sport_Blanco.jpg'),
(15, 'Hoodie Gris', 'Hoodie Gris para entrenamiento y uso deportivo diario.', 686.00, 21, 1, 'Hoodie_Gris.jpg'),
(16, 'Hoodie Marino', 'Hoodie Marino para entrenamiento y uso deportivo diario.', 703.00, 22, 1, 'Hoodie_Marino.jpg'),
(17, 'Hoodie Rojo', 'Hoodie Rojo para entrenamiento y uso deportivo diario.', 720.00, 23, 1, 'Hoodie_Rojo.jpg'),
(18, 'Hoodie Crema', 'Hoodie Crema para entrenamiento y uso deportivo diario.', 737.00, 24, 1, 'Hoodie_Crema.jpg'),
(19, 'Chamarra Training', 'Chamarra Training para entrenamiento y uso deportivo diario.', 754.00, 25, 1, 'Chamarra_Training.jpg'),
(20, 'Rompevientos Azul', 'Rompevientos Azul para entrenamiento y uso deportivo diario.', 771.00, 26, 1, 'Rompevientos_Azul.jpg'),
(21, 'Chamarra Oliva', 'Chamarra Oliva para entrenamiento y uso deportivo diario.', 788.00, 27, 1, 'Chamarra_Oliva.jpg'),
(22, 'Rompevientos Gris', 'Rompevientos Gris para entrenamiento y uso deportivo diario.', 805.00, 28, 1, 'Rompevientos_Gris.jpg'),
(23, 'Rompevientos Lima', 'Rompevientos Lima para entrenamiento y uso deportivo diario.', 822.00, 29, 1, 'Rompevientos_Lima.jpg'),
(24, 'Playera Blanca', 'Playera Blanca para entrenamiento y uso deportivo diario.', 856.00, 31, 1, 'Playera_Blanca.jpg'),
(25, 'Playera Azul', 'Playera Azul para entrenamiento y uso deportivo diario.', 873.00, 32, 1, 'Playera_Azul.jpg'),
(26, 'Playera Grafito', 'Playera Grafito para entrenamiento y uso deportivo diario.', 890.00, 33, 1, 'Playera_Grafito.jpg'),
(27, 'Playera Naranja', 'Playera Naranja para entrenamiento y uso deportivo diario.', 907.00, 34, 1, 'Playera_Naranja.jpg'),
(28, 'Playera Marino', 'Playera Marino para entrenamiento y uso deportivo diario.', 924.00, 35, 1, 'Playera_Marino.jpg'),
(29, 'Playera Vino', 'Playera Vino para entrenamiento y uso deportivo diario.', 941.00, 36, 1, 'Playera_Vino.jpg'),
(30, 'Playera Bicolor', 'Playera Bicolor para entrenamiento y uso deportivo diario.', 958.00, 37, 1, 'Playera_Bicolor.jpg'),
(31, 'Tank Negro', 'Tank Negro para entrenamiento y uso deportivo diario.', 975.00, 38, 1, 'Tank_Negro.jpg'),
(32, 'Tank Azul', 'Tank Azul para entrenamiento y uso deportivo diario.', 992.00, 39, 1, 'Tank_Azul.jpg'),
(33, 'Legging Marino', 'Legging Marino para entrenamiento y uso deportivo diario.', 1026.00, 10, 2, 'Legging_Marino.jpg'),
(34, 'Legging Violeta', 'Legging Violeta para entrenamiento y uso deportivo diario.', 1043.00, 11, 2, 'Legging_Violeta.jpg'),
(35, 'Legging Camuflaje', 'Legging Camuflaje para entrenamiento y uso deportivo diario.', 1060.00, 12, 2, 'Legging_Camuflaje.jpg'),
(36, 'Legging Rosa', 'Legging Rosa para entrenamiento y uso deportivo diario.', 1077.00, 13, 2, 'Legging_Rosa.jpg'),
(37, 'Short Negro', 'Short Negro para entrenamiento y uso deportivo diario.', 1094.00, 14, 2, 'Short_Negro.jpg'),
(38, 'Short Azul', 'Short Azul para entrenamiento y uso deportivo diario.', 1111.00, 15, 2, 'Short_Azul.jpg'),
(39, 'Short Gris', 'Short Gris para entrenamiento y uso deportivo diario.', 1128.00, 16, 2, 'Short_Gris.jpg'),
(40, 'Short Verde', 'Short Verde para entrenamiento y uso deportivo diario.', 1145.00, 17, 2, 'Short_Verde.jpg'),
(41, 'Short Rojo', 'Short Rojo para entrenamiento y uso deportivo diario.', 1162.00, 18, 2, 'Short_Rojo.jpg'),
(42, 'Maleta Training', 'Maleta Training para entrenamiento y uso deportivo diario.', 299.00, 19, 4, 'Maleta_Training.jpg'),
(43, 'Maleta Deportiva Azul', 'Maleta Deportiva Azul para entrenamiento y uso deportivo diario.', 344.00, 20, 4, 'Maleta_Deportiva_Azul.jpg'),
(44, 'Mochila Outdoor', 'Mochila Outdoor para entrenamiento y uso deportivo diario.', 434.00, 22, 4, 'Mochila_Outdoor.jpg'),
(45, 'Botella Acero', 'Botella Acero para entrenamiento y uso deportivo diario.', 479.00, 23, 4, 'Botella_Acero.jpg'),
(46, 'Botella Gris', 'Botella Gris para entrenamiento y uso deportivo diario.', 524.00, 24, 4, 'Botella_Gris.jpg'),
(47, 'Termo Negro', 'Termo Negro para entrenamiento y uso deportivo diario.', 569.00, 25, 4, 'Termo_Negro.jpg'),
(48, 'Botella Rosa', 'Botella Rosa para entrenamiento y uso deportivo diario.', 614.00, 26, 4, 'Botella_Rosa.jpg'),
(49, 'Guantes Training', 'Guantes Training para entrenamiento y uso deportivo diario.', 659.00, 27, 4, 'Guantes_Training.jpg'),
(50, 'Guantes Fitness', 'Guantes Fitness para entrenamiento y uso deportivo diario.', 704.00, 28, 4, 'Guantes_Fitness.jpg');

ALTER TABLE `usuario`   AUTO_INCREMENT = 1;
ALTER TABLE `categoria` AUTO_INCREMENT = 5;
ALTER TABLE `producto`  AUTO_INCREMENT = 51;
ALTER TABLE `pedido`    AUTO_INCREMENT = 1;

COMMIT;
