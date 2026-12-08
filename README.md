# Sistema de Logística para Dark Kitchens y Food Trucks

## Descripción

Sistema diseñado para gestionar y optimizar las operaciones logísticas de Dark Kitchens y Food Trucks.

El sistema permitirá administrar información relacionada con establecimientos, vehículos, productos, inventario, pedidos, rutas y entregas.

## Objetivo

Desarrollar una plataforma que facilite la administración y seguimiento de las operaciones logísticas de Dark Kitchens y Food Trucks.

## Funcionalidades principales

* Gestión de usuarios
* Gestión de Dark Kitchens
* Gestión de Food Trucks
* Gestión de productos
* Gestión de inventario
* Gestión de pedidos
* Gestión de entregas
* Gestión de rutas
* Seguimiento de operaciones
* Reportes y consultas

## Tecnologías


* Base de datos: MySQL
* Control de versiones: GitHub
* Gestión del proyecto: Jira
* Documentación: Confluence

## Documentación

La documentación del proyecto se encuentra en Confluence.
Motor de almacenamiento: InnoDB (soporta transacciones ACID e integridad referencial).
Juego de caracteres: utf8mb4 con intercalación utf8mb4_unicode_ci (soporte completo para acentos, eñes y caracteres especiales).
Propósito: Gestionar la operación integral de un modelo de cocinas virtuales (dark kitchens), abarcando administración multi-marca y multi-sucursal, menús, recetas estandarizadas, control de inventario por cocina, recepción de pedidos desde plataformas de delivery, asignación de repartidores y trazabilidad del consumo de insumos.
2. Arquitectura por Módulos
Módulo	Tablas que lo integran	Responsabilidad
1. Catálogos Base	estado, plataforma, categoria, unidad_medida	Estandarizar códigos de 2 caracteres (CHAR(2)) usados en todo el sistema para evitar redundancia de texto.
2. Entidades Principales	direccion, restaurante, sucursal, repartidor	Definir la infraestructura física, las marcas comerciales y el personal de entrega.
3. Productos e Inventario	platillo, insumo, receta, sucursal_insumo_detalle	Administrar el menú por marca, materias primas, composición exacta de cada platillo y existencias por sucursal.
4. Pedidos y Trazabilidad	pedido, detalle_pedido, asignacion_repartidor, detalle_pedido_insumo	Controlar el ciclo de vida de cada orden, el reparto y la bitácora exacta de inventario consumido.
3. Diccionario de Tablas y Restricciones
Módulo 1: Catálogos Base
estado (PK: codigo): Catálogo transversal de estatus (ej. AC Activo, IN Inactivo, PE Pendiente, PR En Preparación, EC En Camino, EN Entregado, CA Cancelado).
plataforma (PK: codigo): Canales de venta externos o propios (ej. Uber Eats, Rappi, DiDi Food, Sitio Web).
categoria (PK: codigo): Agrupación comercial de platillos (ej. Hamburguesas, Tacos, Bebidas).
unidad_medida (PK: codigo): Unidades de cuantificación para insumos (ej. Kilogramos, Piezas, Litros).
Módulo 2: Entidades Principales
direccion (PK: id_direccion): Domicilios físicos de las cocinas. Nota: No usa AUTO_INCREMENT, el ID debe asignarse manualmente.
restaurante (PK: id_restaurante | FK: codigo_estado): Marcas culinarias registradas. Inicia en estado 'AC'.
sucursal (PK: id_sucursal | FK: restaurante_id_restaurante, direccion_id_direccion | UQ: nombre): Ubicaciones físicas operativas de un restaurante. El nombre no puede repetirse.
repartidor (PK: id_repartidor | FK: codigo_estado): Personal encargado de entregas (teléfono a 10 dígitos).
Módulo 3: Productos, Insumos y Recetas
platillo (PK: id_platillo | FK: id_restaurante, codigo_categoria, codigo_estado): Productos del menú con precio de venta (costo_venta).
insumo (PK: id_insumo | FK: codigo_unidad_medida): Ingredientes o materias primas con costo unitario referencial.
receta (PK compuesta: id_platillo, id_insumo | FK: id_platillo, id_insumo): Relación N:M que define la cantidad exacta (DECIMAL(10,3)) de cada ingrediente por platillo.
sucursal_insumo_detalle (PK: id_sucursal_insumo | FK: sucursal_id_sucursal, insumo_id_insumo, estado_codigo | UQ: (sucursal_id_sucursal, insumo_id_insumo)): Inventario en tiempo real por cocina. La llave única impide duplicar el mismo insumo dentro de una misma sucursal.
Módulo 4: Pedidos y Trazabilidad Operativa
pedido (PK: id_pedido | FK: codigo_plataforma, codigo_estado, sucursal_id_sucursal): Encabezado de la orden. Su consecutivo inicia en 1001 y su estado inicial por defecto es 'PE' (Pendiente).
detalle_pedido (PK compuesta: id_pedido, id_platillo | FK: id_pedido, id_platillo): Partidas o platillos incluidos en cada orden.
asignacion_repartidor (PK: folio | FK: id_repartidor, id_pedido | UQ: id_pedido): Vincula un pedido con un repartidor. La restricción UNIQUE en id_pedido asegura una relación 1 a 1 (un pedido solo tiene un repartidor asignado).
detalle_pedido_insumo (PK compuesta: id_pedido, id_platillo, id_insumo | FK: id_pedido, id_platillo, id_insumo): Bitácora de auditoría que registra cuánto material se gastó (cantidad_consumida) y cuál era la existencia en sucursal (sucursal_insumo_detalle_cantidad) al procesar la orden.
4. Reglas de Integridad y Negocio
Protección histórica (NO ACTION): Todas las llaves foráneas están configuradas con ON DELETE NO ACTION ON UPDATE NO ACTION, evitando eliminar catálogos, restaurantes, platillos o insumos que ya tengan historial de pedidos o recetas.
Trazabilidad temporal: La tabla pedido registra hora_solicitud, hora_aceptado y hora_entrega, mientras que asignacion_repartidor registra hora_salida, permitiendo medir tiempos de preparación y entrega (SLA).
Consistencia de inventario: Al pasar un pedido a preparación, la aplicación debe ejecutar dentro de una transacción: actualizar sucursal_insumo_detalle (descontando cantidad * receta.cantidad_requerida) e insertar el respaldo en detalle_pedido_insumo.
