-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 11-12-2025 a las 22:12:51
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `restaurante`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_pedido`
--

CREATE TABLE `detalle_pedido` (
  `id` int(11) NOT NULL,
  `pedido_id` int(11) NOT NULL,
  `producto_id` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `precio_unitario` decimal(10,2) NOT NULL,
  `notas` text DEFAULT NULL,
  `estado_preparacion` varchar(20) DEFAULT 'pendiente'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_pedido`
--

INSERT INTO `detalle_pedido` (`id`, `pedido_id`, `producto_id`, `cantidad`, `precio_unitario`, `notas`, `estado_preparacion`) VALUES
(47, 14, 24, 1, 85.00, '', 'pendiente'),
(48, 14, 25, 1, 95.00, '', 'pendiente'),
(49, 14, 51, 1, 36.00, '', 'listo'),
(50, 15, 24, 1, 85.00, '', 'entregado'),
(51, 15, 50, 1, 26.00, '', 'listo'),
(52, 16, 24, 1, 85.00, '', 'entregado'),
(53, 16, 34, 1, 84.00, '', 'entregado'),
(54, 16, 85, 1, 95.00, '', 'entregado'),
(55, 17, 35, 1, 80.00, '', 'entregado'),
(56, 17, 36, 1, 78.00, '', 'entregado');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id` int(11) NOT NULL,
  `mesa` varchar(20) NOT NULL,
  `mesero_id` int(11) DEFAULT NULL,
  `mesero_nombre` varchar(100) DEFAULT NULL,
  `fecha_hora` datetime DEFAULT current_timestamp(),
  `estado` enum('pendiente','servido','pagado','cancelado') DEFAULT 'pendiente',
  `total` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id`, `mesa`, `mesero_id`, `mesero_nombre`, `fecha_hora`, `estado`, `total`) VALUES
(14, 'Mesa 1', 2, 'Edgar', '2025-11-29 22:55:51', 'pagado', 216.00),
(15, 'Mesa 1', 2, 'Edgar', '2025-12-01 00:38:36', 'pagado', 111.00),
(16, 'Mesa 1', 2, 'Edgar', '2025-12-01 00:49:01', 'pagado', 264.00),
(17, 'Mesa 1', 4, 'Gerson', '2025-12-11 14:57:25', 'pendiente', 158.00);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `productos`
--

CREATE TABLE `productos` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `categoria` varchar(50) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `disponible` tinyint(1) DEFAULT 1,
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `productos`
--

INSERT INTO `productos` (`id`, `nombre`, `precio`, `categoria`, `descripcion`, `disponible`, `creado_en`) VALUES
(1, 'Orden de Lengua Chica', 120.00, 'comida', 'Orden pequeña de lengua', 1, '2025-10-08 04:07:01'),
(2, 'Orden de Lengua Grande', 240.00, 'comida', 'Orden grande de lengua', 1, '2025-10-08 04:07:01'),
(3, 'Orden de Pata Chica', 120.00, 'comida', 'Orden pequeña de pata', 1, '2025-10-08 04:07:01'),
(4, 'Orden de Pata Grande', 240.00, 'comida', 'Orden grande de pata', 1, '2025-10-08 04:07:01'),
(5, 'Orden Mixta Chica', 130.00, 'comida', 'Orden pequeña mixta', 1, '2025-10-08 04:07:01'),
(6, 'Orden Mixta Grande', 265.00, 'comida', 'Orden grande mixta', 1, '2025-10-08 04:07:01'),
(7, 'Tacos Mixtos', 100.00, 'comida', '6 tacos mixtos partidos a la mitad', 1, '2025-10-08 04:07:01'),
(8, 'LINALOE', 600.00, 'comida', 'Tacos, enchiladas verdes, 1/2 mixta, chalupas, tostadas sencillas', 1, '2025-10-08 04:07:01'),
(9, 'Chilitos Rellenos', 30.00, 'comida', 'SOLO LOS JUEVES', 1, '2025-10-08 04:07:01'),
(10, 'Atole del Día Chico', 36.00, 'bebida', 'Atole chico del día', 1, '2025-10-08 04:07:01'),
(11, 'Atole del Día 1/2 Litro', 80.00, 'bebida', 'Atole medio litro', 1, '2025-10-08 04:07:01'),
(12, 'Atole del Día 1 Litro', 160.00, 'bebida', 'Atole 1 litro', 1, '2025-10-08 04:07:01'),
(13, 'Café de Olla', 30.00, 'bebida', 'Café de olla tradicional', 1, '2025-10-08 04:07:01'),
(14, 'Tamales de Queso con Pasas', 36.00, 'comida', 'Tamales de queso con pasas', 1, '2025-10-08 04:07:01'),
(15, 'Tamales Oaxaqueños Verdes de Pollo', 37.00, 'comida', 'Tamales oaxaqueños verdes', 1, '2025-10-08 04:07:01'),
(16, 'Tamales Oaxaqueños Rojos de Pollo', 37.00, 'comida', 'Tamales oaxaqueños rojos', 1, '2025-10-08 04:07:01'),
(17, 'Tamales Nejos', 26.00, 'comida', 'Tamales nejos - Disponibles domingos 14:00hrs', 1, '2025-10-08 04:07:01'),
(18, 'Tamales de Frijol', 26.00, 'comida', 'Tamales de frijol - Disponibles domingos 14:00hrs', 1, '2025-10-08 04:07:01'),
(19, 'Tacos Ahogados', 80.00, 'comida', 'Pollo, pierna, picadillo, longaniza, tinga, requesón o papa', 1, '2025-10-08 04:07:01'),
(20, 'Sopes Linaloe', 78.00, 'comida', 'Pollo, pierna, picadillo, longaniza o tinga', 1, '2025-10-08 04:07:01'),
(21, 'Sopes Sencillos', 56.00, 'comida', 'Con crema y queso', 1, '2025-10-08 04:07:01'),
(22, 'Tacos Tiernos o Dorados', 70.00, 'comida', 'Pollo, pierna, picadillo, longaniza o tinga', 1, '2025-10-08 04:07:01'),
(23, 'Chilaquiles Verdes', 80.00, 'comida', 'Chilaquiles verdes', 1, '2025-10-08 04:07:02'),
(24, 'Chilaquiles Linaloe', 85.00, 'comida', 'Verdes con chicharrón', 1, '2025-10-08 04:07:02'),
(25, 'Chilaquiles Linaloe con Carne', 95.00, 'comida', 'Con pollo, pierna, picadillo, huevo, longaniza o tinga', 1, '2025-10-08 04:07:02'),
(26, 'Tostadas Sencillas con Verdura', 56.00, 'comida', 'Tostadas con verdura', 1, '2025-10-08 04:07:02'),
(27, 'Tostadas Sencillas', 50.00, 'comida', 'Frijol, crema y queso', 1, '2025-10-08 04:07:02'),
(28, 'Tostadas con Carne', 84.00, 'comida', 'Pollo, pierna, picadillo, longaniza o tinga', 1, '2025-10-08 04:07:02'),
(29, 'Tostadas de Pata y Lengua', 96.00, 'comida', 'Tostadas de pata y lengua', 1, '2025-10-08 04:07:02'),
(30, 'Quesadillas Doradas', 84.00, 'comida', 'Papa, pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(31, 'Quesadillas Ahogadas', 72.00, 'comida', 'Papa, pollo, picadillo, pierna, longaniza o queso', 1, '2025-10-08 04:07:02'),
(32, 'Enchiladas Verdes', 84.00, 'comida', 'Pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(33, 'Enchiladas Rojas', 74.00, 'comida', 'Pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(34, 'Enchiladas Ahogadas', 84.00, 'comida', 'Pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(35, 'Enchiladas Linaloe', 80.00, 'comida', 'Rojas de chile guajillo con papa y zanahoria - pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(36, 'Enchiladas Potosinas', 78.00, 'comida', 'Rojas de chile guajillo rellenas de queso fresco', 1, '2025-10-08 04:07:02'),
(37, 'Enmoladas', 88.00, 'comida', 'Pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(38, 'Enfrijoladas', 75.00, 'comida', 'Pollo, pierna, picadillo, longaniza o queso', 1, '2025-10-08 04:07:02'),
(39, 'Pozole Blanco Mini', 90.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón - Jueves a Domingo', 1, '2025-10-08 04:07:02'),
(40, 'Pozole Blanco Chico', 95.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón - Jueves a Domingo', 1, '2025-10-08 04:07:02'),
(41, 'Pozole Blanco Grande', 100.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón - Jueves a Domingo', 1, '2025-10-08 04:07:02'),
(42, 'Pozole Verde Mini', 100.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón', 1, '2025-10-08 04:07:02'),
(43, 'Pozole Verde Chico', 105.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón', 1, '2025-10-08 04:07:02'),
(44, 'Pozole Verde Grande', 115.00, 'comida', 'Incluye: tacos, tostadas, aguacate, chicharrón, orégano, chile y limón', 1, '2025-10-08 04:07:02'),
(45, 'Elopozole', 100.00, 'comida', 'Pollo o puerco', 1, '2025-10-08 04:07:02'),
(46, 'Refresco 600ml', 38.00, 'bebida', 'Refresco de 600ml', 1, '2025-10-08 04:07:02'),
(47, 'Refresco 500ml', 36.00, 'bebida', 'Refresco de 500ml', 1, '2025-10-08 04:07:02'),
(48, 'Agua Natural Chica 500ml', 26.00, 'bebida', 'Agua natural pequeña', 1, '2025-10-08 04:07:02'),
(49, 'Agua Natural Grande 1 Litro', 36.00, 'bebida', 'Agua natural 1 litro', 1, '2025-10-08 04:07:02'),
(50, 'Agua de Sabor Chica 500ml', 26.00, 'bebida', 'Agua de sabor pequeña', 1, '2025-10-08 04:07:02'),
(51, 'Agua de Sabor Grande 1 Litro', 36.00, 'bebida', 'Agua de sabor 1 litro', 1, '2025-10-08 04:07:02'),
(52, 'Naranjada Mineral', 70.00, 'bebida', 'Naranjada con agua mineral', 1, '2025-10-08 04:07:02'),
(53, 'Naranjada Natural', 70.00, 'bebida', 'Naranjada con agua natural', 1, '2025-10-08 04:07:02'),
(54, 'Limonada Mineral', 70.00, 'bebida', 'Limonada con agua mineral', 1, '2025-10-08 04:07:02'),
(55, 'Limonada Natural', 70.00, 'bebida', 'Limonada con agua natural', 1, '2025-10-08 04:07:02'),
(56, 'Jarra de Agua de Sabor', 95.00, 'bebida', 'Jarra de agua de sabor', 1, '2025-10-08 04:07:02'),
(57, 'Heineken 0.0', 45.00, 'bebida', 'Cerveza sin alcohol', 1, '2025-10-08 04:07:02'),
(58, 'Cerveza Tecate Light', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(59, 'Cerveza Tecate Roja', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(60, 'Cerveza XX Lager', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(61, 'Cerveza XX Ambar', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(62, 'Cerveza XX Ultra', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(63, 'Cerveza Bohemia Cristal', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(64, 'Cerveza Bohemia Clara', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(65, 'Cerveza Bohemia Obscura', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(66, 'Cerveza Amstel Ultra', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(67, 'Cerveza Heineken Silver', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(68, 'Cerveza Negra Modelo', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(69, 'Cerveza Modelo Especial', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(70, 'Cerveza Victoria', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(71, 'Cerveza Corona', 45.00, 'bebida', 'Cerveza nacional', 1, '2025-10-08 04:07:02'),
(72, 'Michelada', 75.00, 'bebida', 'Cerveza preparada con limón y sal', 1, '2025-10-08 04:07:02'),
(73, 'Cubana', 65.00, 'bebida', 'Bebida preparada cubana', 1, '2025-10-08 04:07:02'),
(74, 'Clamatada', 75.00, 'bebida', 'Cerveza preparada con clamato', 1, '2025-10-08 04:07:02'),
(75, 'Mezcalillo', 90.00, 'bebida', 'Mezcal', 1, '2025-10-08 04:07:02'),
(76, 'Tacos Extra para Pozole', 12.00, 'comida', 'Tacos adicionales', 1, '2025-10-08 04:07:02'),
(77, 'Tostada Extra para Pozole', 10.00, 'comida', 'Tostadas adicionales', 1, '2025-10-08 04:07:02'),
(78, 'Orden de Chicharrón', 40.00, 'comida', 'Orden de chicharrón', 1, '2025-10-08 04:07:02'),
(79, 'Orden de Aguacate', 55.00, 'comida', 'Orden de aguacate', 1, '2025-10-08 04:07:02'),
(80, 'Pedazo de Lengua', 45.00, 'comida', 'Pedazo de lengua extra', 1, '2025-10-08 04:07:02'),
(81, 'Postre del Día', 78.00, 'comida', 'Postre especial del día', 1, '2025-10-08 04:07:02'),
(82, 'Flan Horneado', 48.00, 'comida', 'Flan horneado tradicional', 1, '2025-10-08 04:07:02'),
(83, 'Cochinita', 115.00, 'comida', 'Incluye: sopa, frijoles y tortillas - Domingos 14:00hrs', 1, '2025-10-08 04:07:02'),
(84, 'Mole Verde', 95.00, 'comida', 'Incluye: sopa, frijoles y tortillas - Domingos 14:00hrs', 1, '2025-10-08 04:07:02'),
(85, 'Mole Rojo', 95.00, 'comida', 'Incluye: sopa, frijoles y tortillas - Domingos 14:00hrs', 1, '2025-10-08 04:07:02'),
(86, 'Chile de Ciruela', 95.00, 'comida', 'Incluye: sopa, frijoles y tortillas - Domingos 14:00hrs', 1, '2025-10-08 04:07:02');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `usuario` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `rol` enum('admin','mesero','cocina') NOT NULL,
  `activo` tinyint(1) DEFAULT 1,
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp(),
  `must_change_password` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `nombre`, `usuario`, `password`, `rol`, `activo`, `creado_en`, `must_change_password`) VALUES
(1, 'root', 'root', '24052004', 'admin', 1, '2025-10-08 03:34:54', 1),
(2, 'Edgar Calderon', 'Edgar', '1234', 'mesero', 1, '2025-10-08 03:35:30', 1),
(3, 'cocina', 'cocina', '1234', 'cocina', 1, '2025-10-08 04:12:56', 1),
(4, 'Gerson Morales', 'Gerson', '1234', 'mesero', 1, '2025-10-08 04:23:02', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ventas`
--

CREATE TABLE `ventas` (
  `id` int(11) NOT NULL,
  `pedido_id` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `fecha` datetime DEFAULT current_timestamp(),
  `metodo_pago` enum('efectivo','tarjeta','transferencia') DEFAULT 'efectivo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ventas`
--

INSERT INTO `ventas` (`id`, `pedido_id`, `total`, `fecha`, `metodo_pago`) VALUES
(41, 14, 216.00, '2025-11-29 23:46:42', 'efectivo'),
(42, 15, 111.00, '2025-12-01 00:44:38', 'tarjeta'),
(43, 16, 264.00, '2025-12-01 00:53:17', 'efectivo');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pedido_id` (`pedido_id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indices de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_mesero_id` (`mesero_id`);

--
-- Indices de la tabla `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario` (`usuario`);

--
-- Indices de la tabla `ventas`
--
ALTER TABLE `ventas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pedido_id` (`pedido_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT de la tabla `productos`
--
ALTER TABLE `productos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=87;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD CONSTRAINT `detalle_pedido_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `detalle_pedido_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE;

--
-- Filtros para la tabla `ventas`
--
ALTER TABLE `ventas`
  ADD CONSTRAINT `ventas_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
