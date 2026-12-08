-- =============================================================================
-- SCRIPT DML: POBLADO DE DATOS DE PRUEBA COMENTADO
-- Base de Datos: bd_cocina_virtual_v2
-- =============================================================================

USE `bd_cocina_virtual_v2`;

-- Se usa una transacción para asegurar que se inserten todos los datos o ninguno
START TRANSACTION;

-- -----------------------------------------------------------------------------
-- 1. Carga de Catálogos Base (deben cargarse primero por ser referenciados)
-- -----------------------------------------------------------------------------
INSERT INTO `estado` (`codigo`, `nombre`) VALUES
('AC', 'Activo'),         -- Entidades o insumos habilitados
('IN', 'Inactivo'),       -- Entidades suspendidas o bajas temporales
('PE', 'Pendiente'),      -- Pedido recibido aún sin aceptar
('PR', 'En Preparación'), -- Pedido aceptado cocinándose
('EC', 'En Camino'),      -- Pedido en ruta con repartidor
('EN', 'Entregado'),      -- Pedido finalizado con éxito
('CA', 'Cancelado');      -- Pedido anulado

INSERT INTO `plataforma` (`codigo`, `nombre`) VALUES
('UE', 'Uber Eats'),
('RP', 'Rappi'),
('DD', 'DiDi Food'),
('WD', 'Sitio Web Directo');

INSERT INTO `categoria` (`codigo`, `nombre`) VALUES
('HB', 'Hamburguesas'),
('TC', 'Tacos'),
('AC', 'Acompañamientos'),
('BE', 'Bebidas');

INSERT INTO `unidad_medida` (`codigo`, `nombre`) VALUES
('KG', 'Kilogramos'),
('GR', 'Gramos'),
('LT', 'Litros'),
('PZ', 'Piezas');

-- -----------------------------------------------------------------------------
-- 2. Carga de Entidades Principales
-- -----------------------------------------------------------------------------
-- Direcciones físicas de las cocinas (IDs explícitos porque no es AUTO_INCREMENT)
INSERT INTO `direccion` (`id_direccion`, `calle`, `num_exterior`, `num_interior`, `colonia`, `codigo_postal`) VALUES
(1, 'Av. Álvaro Obregón', '185', 'Local B', 'Roma Norte', '06700'),
(2, 'Av. Presidente Masaryk', '310', 'Piso 1', 'Polanco', '11560'),
(3, 'Av. Universidad', '940', NULL, 'Narvarte Poniente', '03020');

-- Dos marcas virtuales activas
INSERT INTO `restaurante` (`id_restaurante`, `nombre`, `codigo_estado`) VALUES
(1, 'La Brasa Burger Co.', 'AC'),
(2, 'Taquería El Fuego Urbano', 'AC');

-- Tres sucursales asignadas a sus respectivas marcas y direcciones
INSERT INTO `sucursal` (`id_sucursal`, `nombre`, `restaurante_id_restaurante`, `direccion_id_direccion`) VALUES
(1, 'La Brasa - Roma Norte', 1, 1),
(2, 'La Brasa - Polanco', 1, 2),
(3, 'El Fuego - Narvarte', 2, 3);

-- Tres repartidores (dos activos y uno inactivo para probar filtros de estado)
INSERT INTO `repartidor` (`id_repartidor`, `nombre_completo`, `telefono`, `codigo_estado`) VALUES
(1, 'Carlos Eduardo Mendoza López', '5512348901', 'AC'),
(2, 'Fernanda Sofía Ramírez Cruz', '5598765432', 'AC'),
(3, 'Diego Alejandro Torres Vega', '5545671234', 'IN');

-- -----------------------------------------------------------------------------
-- 3. Carga de Productos, Insumos, Recetas e Inventario
-- -----------------------------------------------------------------------------
-- Platillos pertenecientes a cada restaurante
INSERT INTO `platillo` (`id_platillo`, `id_restaurante`, `nombre`, `costo_venta`, `codigo_categoria`, `codigo_estado`) VALUES
(1, 1, 'Hamburguesa Clásica Brasa', 165.00, 'HB', 'AC'),
(2, 1, 'Hamburguesa Doble Queso', 210.00, 'HB', 'AC'),
(3, 1, 'Papas a la Francesa Medianas', 65.00, 'AC', 'AC'),
(4, 1, 'Refresco de Cola 355ml', 35.00, 'BE', 'AC'),
(5, 2, 'Orden de 4 Tacos al Pastor', 110.00, 'TC', 'AC'),
(6, 2, 'Agua de Horchata 500ml', 40.00, 'BE', 'AC');

-- Insumos base con su unidad de medida y costo aproximado
INSERT INTO `insumo` (`id_insumo`, `nombre`, `codigo_unidad_medida`, `costo_individual`) VALUES
(1, 'Pan Brioche', 'PZ', 8.50),
(2, 'Carne de Res Premium', 'KG', 180.00),
(3, 'Queso Cheddar Rebanado', 'PZ', 4.00),
(4, 'Papa Congelada Corte Delgado', 'KG', 55.00),
(5, 'Lata Refresco de Cola 355ml', 'PZ', 12.00),
(6, 'Tortilla de Maíz Taquera', 'PZ', 0.80),
(7, 'Carne al Pastor Adobada', 'KG', 160.00),
(8, 'Piña Fresca Picada', 'KG', 35.00),
(9, 'Concentrado de Horchata', 'LT', 45.00);

-- Composición exacta de cada platillo (receta)
INSERT INTO `receta` (`id_platillo`, `id_insumo`, `cantidad_requerida`) VALUES
(1, 1, 1.000), (1, 2, 0.150), (1, 3, 1.000), -- Hamburguesa Clásica
(2, 1, 1.000), (2, 2, 0.300), (2, 3, 2.000), -- Hamburguesa Doble Queso
(3, 4, 0.250),                               -- Papas a la Francesa
(4, 5, 1.000),                               -- Refresco en lata
(5, 6, 4.000), (5, 7, 0.200), (5, 8, 0.040), -- Orden de 4 Tacos al Pastor
(6, 9, 0.100);                               -- Agua de Horchata

-- Existencias actuales en cada sucursal
INSERT INTO `sucursal_insumo_detalle` (`sucursal_id_sucursal`, `insumo_id_insumo`, `cantidad_actual`, `estado_codigo`) VALUES
-- Sucursal 1 (Roma Norte)
(1, 1, 120.00, 'AC'), (1, 2, 25.50, 'AC'), (1, 3, 150.00, 'AC'), (1, 4, 30.00, 'AC'), (1, 5, 80.00, 'AC'),
-- Sucursal 2 (Polanco)
(2, 1, 90.00, 'AC'),  (2, 2, 18.00, 'AC'), (2, 3, 100.00, 'AC'), (2, 4, 20.00, 'AC'), (2, 5, 60.00, 'AC'),
-- Sucursal 3 (Narvarte)
(3, 6, 500.00, 'AC'), (3, 7, 35.00, 'AC'), (3, 8, 8.00, 'AC'),   (3, 9, 12.00, 'AC');

-- -----------------------------------------------------------------------------
-- 4. Carga de Pedidos, Reparto y Trazabilidad de Insumos
-- -----------------------------------------------------------------------------
-- Cuatro pedidos que ilustran cada etapa del flujo operativo
INSERT INTO `pedido` (`id_pedido`, `codigo_plataforma`, `codigo_estado`, `hora_solicitud`, `hora_aceptado`, `hora_entrega`, `sucursal_id_sucursal`) VALUES
(1001, 'UE', 'EN', '2026-12-07 13:10:00', '2026-12-07 13:12:00', '2026-12-07 13:45:00', 1), -- Entregado
(1002, 'RP', 'EC', '2026-12-07 19:20:00', '2026-12-07 19:22:00', NULL, 3),                  -- En Camino
(1003, 'DD', 'PR', '2026-12-07 20:15:00', '2026-12-07 20:16:30', NULL, 2),                  -- En Preparación
(1004, 'WD', 'PE', '2026-12-07 20:35:00', NULL, NULL, 1);                                   -- Pendiente

-- Platillos incluidos en cada orden
INSERT INTO `detalle_pedido` (`id_pedido`, `id_platillo`, `cantidad`) VALUES
(1001, 1, 2), (1001, 3, 1), (1001, 4, 2), -- Pedido 1001
(1002, 5, 3), (1002, 6, 2),               -- Pedido 1002
(1003, 2, 1), (1003, 3, 1),               -- Pedido 1003
(1004, 1, 1), (1004, 4, 1);               -- Pedido 1004

-- Asignación logística únicamente para órdenes que ya salieron de cocina (1001 y 1002)
INSERT INTO `asignacion_repartidor` (`folio`, `id_repartidor`, `id_pedido`, `hora_salida`) VALUES
(1, 1, 1001, '2026-12-07 13:26:00'),
(2, 2, 1002, '2026-12-07 19:38:00');

-- Auditoría de insumos consumidos (cantidad * receta) para órdenes ya procesadas en cocina.
-- El pedido 1004 no se registra aquí porque sigue Pendiente ('PE').
INSERT INTO `detalle_pedido_insumo` (`id_pedido`, `id_platillo`, `id_insumo`, `cantidad_consumida`, `sucursal_insumo_detalle_cantidad`) VALUES
-- Consumo del pedido 1001 (Sucursal 1)
(1001, 1, 1, 2.000, 120.00),
(1001, 1, 2, 0.300, 25.50),
(1001, 1, 3, 2.000, 150.00),
(1001, 3, 4, 0.250, 30.00),
(1001, 4, 5, 2.000, 80.00),
-- Consumo del pedido 1002 (Sucursal 3)
(1002, 5, 6, 12.000, 500.00),
(1002, 5, 7, 0.600,  35.00),
(1002, 5, 8, 0.120,  8.00),
(1002, 6, 9, 0.200,  12.00),
-- Consumo del pedido 1003 (Sucursal 2)
(1003, 2, 1, 1.000, 90.00),
(1003, 2, 2, 0.300, 18.00),
(1003, 2, 3, 2.000, 100.00),
(1003, 3, 4, 0.250, 20.00);

-- Confirma de forma permanente todas las inserciones realizadas
COMMIT;
