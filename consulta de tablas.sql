USE `bd_cocina_virtual_v2`;

-- 1. Catálogos Base
SELECT * FROM `estado`;
SELECT * FROM `plataforma`;
SELECT * FROM `categoria`;
SELECT * FROM `unidad_medida`;

-- 2. Entidades Principales
SELECT * FROM `direccion`;
SELECT * FROM `restaurante`;
SELECT * FROM `sucursal`;
SELECT * FROM `repartidor`;

-- 3. Productos, Insumos, Recetas e Inventario
SELECT * FROM `platillo`;
SELECT * FROM `insumo`;
SELECT * FROM `receta`;
SELECT * FROM `sucursal_insumo_detalle`;

-- 4. Pedidos y Trazabilidad Operativa
SELECT * FROM `pedido`;
SELECT * FROM `detalle_pedido`;
SELECT * FROM `asignacion_repartidor`;
SELECT * FROM `detalle_pedido_insumo`;
