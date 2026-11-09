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
  `imagen`       varchar(500) DEFAULT NULL,
  `id_categoria` int NOT NULL,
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
INSERT INTO `producto` (`id_producto`, `nombre`, `descripcion`, `precio`, `stock`, `imagen`, `id_categoria`) VALUES
(1, 'Urban Runner Pro',   'Amortiguación reactiva para asfalto y pista.',       1649.00, 20, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=600&q=80', 3),
(2, 'Training Flex',      'Tela transpirable de secado rápido.',                 594.00, 35, 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?auto=format&fit=crop&w=600&q=80', 1),
(3, 'Street Motion',      'Estilo urbano con suela antiderrapante.',            1329.00, 15, 'https://images.unsplash.com/photo-1556906781-9a412961c28c?auto=format&fit=crop&w=600&q=80', 3),
(4, 'Performance Hoodie', 'Abrigo ligero para antes y después de entrenar.',     879.00, 25, 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=600&q=80', 1),
(5, 'Active Essential',   'Mallas de compresión para máxima libertad.',          719.00, 30, 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=600&q=80', 2),
(6, 'Sport Classic',      'El clásico retornado con materiales actuales.',      1311.00,  4, 'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?auto=format&fit=crop&w=600&q=80', 3),
(7, 'Kit Training Essentials', 'Guantes, banda y botella para tu rutina diaria.', 459.00, 40, 'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=600&q=80', 4);

ALTER TABLE `usuario`   AUTO_INCREMENT = 1;
ALTER TABLE `categoria` AUTO_INCREMENT = 5;
ALTER TABLE `producto`  AUTO_INCREMENT = 8;
ALTER TABLE `pedido`    AUTO_INCREMENT = 1;

COMMIT;
