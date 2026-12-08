-- ==============================================
-- SCRIPT DDL: CREACIÓN DE ESTRUCTURA
-- Base de Datos: bd_cocina_virtual_v3
-- ==============================================

-- Respalda las variables de entorno actuales y desactiva validaciones temporalmente
-- para permitir crear tablas y llaves foráneas sin bloqueos por orden de creación.
SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- Reinicia la base de datos eliminándola si existe y creándola con soporte Unicode completo
DROP SCHEMA IF EXISTS `bd_cocina_virtual_v2`;
CREATE SCHEMA IF NOT EXISTS `bd_cocina_virtual_v2` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `bd_cocina_virtual_v2`;

-- -----------------------------------------------------------------------------
-- SECCIÓN 1: CATÁLOGOS BASE
-- Tablas de referencia con códigos cortos (CHAR(2)) para normalizar valores fijos.
-- -----------------------------------------------------------------------------

-- Catálogo general de estados (usado en restaurantes, platillos, repartidores, stock y pedidos)
CREATE TABLE IF NOT EXISTS `estado` (
  `codigo` CHAR(2) NOT NULL,               -- Clave abreviada (ej. 'AC', 'PE', 'EN')
  `nombre` VARCHAR(20) NOT NULL,           -- Descripción legible del estado
  PRIMARY KEY (`codigo`)
) ENGINE = InnoDB;

-- Catálogo de canales o aplicaciones de venta externa/propia
CREATE TABLE IF NOT EXISTS `plataforma` (
  `codigo` CHAR(2) NOT NULL,               -- Clave de plataforma (ej. 'UE', 'RP')
  `nombre` VARCHAR(50) NOT NULL,           -- Nombre comercial (ej. Uber Eats, Rappi)
  PRIMARY KEY (`codigo`)
) ENGINE = InnoDB;

-- Catálogo de clasificación gastronómica para los platillos
CREATE TABLE IF NOT EXISTS `categoria` (
  `codigo` CHAR(2) NOT NULL,               -- Clave de categoría (ej. 'HB', 'TC')
  `nombre` VARCHAR(50) NOT NULL,           -- Nombre de la categoría
  PRIMARY KEY (`codigo`)
) ENGINE = InnoDB;

-- Catálogo de unidades de medida para cuantificar los insumos
CREATE TABLE IF NOT EXISTS `unidad_medida` (
  `codigo` CHAR(2) NOT NULL,               -- Clave de unidad (ej. 'KG', 'PZ', 'LT')
  `nombre` VARCHAR(50) NOT NULL,           -- Nombre completo de la unidad
  PRIMARY KEY (`codigo`)
) ENGINE = InnoDB;

-- -----------------------------------------------------------------------------
-- SECCIÓN 2: ENTIDADES PRINCIPALES
-- Infraestructura de marcas, sucursales físicas, ubicaciones y repartidores.
-- -----------------------------------------------------------------------------

-- Almacena domicilios físicos. Nota: su PK no es AUTO_INCREMENT (se asigna manualmente).
CREATE TABLE IF NOT EXISTS `direccion` (
  `id_direccion` INT NOT NULL,             -- Identificador manual de la dirección
  `calle` VARCHAR(100) NULL,               -- Nombre de la calle o avenida
  `num_exterior` VARCHAR(10) NULL,         -- Número exterior del inmueble
  `num_interior` VARCHAR(10) NULL,         -- Interior, local o piso (opcional)
  `colonia` VARCHAR(50) NULL,              -- Colonia o barrio
  `codigo_postal` CHAR(5) NULL,            -- Código postal a 5 dígitos
  PRIMARY KEY (`id_direccion`)
) ENGINE = InnoDB;

-- Marcas o conceptos de restaurante que operan en la cocina virtual
CREATE TABLE IF NOT EXISTS `restaurante` (
  `id_restaurante` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(100) NOT NULL,          -- Nombre comercial de la marca
  `codigo_estado` CHAR(2) NOT NULL DEFAULT 'AC', -- Por defecto inicia Activo ('AC')
  PRIMARY KEY (`id_restaurante`),
  INDEX `fk_restaurante_estado_idx` (`codigo_estado` ASC),
  CONSTRAINT `fk_restaurante_estado`
    FOREIGN KEY (`codigo_estado`)
    REFERENCES `estado` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION -- Impide borrar un estado en uso
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- Cocinas o puntos operativos vinculados a un restaurante y a una dirección
CREATE TABLE IF NOT EXISTS `sucursal` (
  `id_sucursal` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(50) NOT NULL,           -- Nombre identificador único de la sucursal
  `restaurante_id_restaurante` INT NOT NULL, -- Marca a la que pertenece
  `direccion_id_direccion` INT NOT NULL,   -- Ubicación física de la cocina
  PRIMARY KEY (`id_sucursal`),
  UNIQUE INDEX `nombre_UNIQUE` (`nombre` ASC), -- Evita dos sucursales con igual nombre
  INDEX `fk_sucursal_restaurante_idx` (`restaurante_id_restaurante` ASC),
  INDEX `fk_sucursal_direccion_idx` (`direccion_id_direccion` ASC),
  CONSTRAINT `fk_sucursal_restaurante`
    FOREIGN KEY (`restaurante_id_restaurante`)
    REFERENCES `restaurante` (`id_restaurante`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_sucursal_direccion`
    FOREIGN KEY (`direccion_id_direccion`)
    REFERENCES `direccion` (`id_direccion`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- Registro de repartidores disponibles para entregas
CREATE TABLE IF NOT EXISTS `repartidor` (
  `id_repartidor` BIGINT NOT NULL AUTO_INCREMENT,
  `nombre_completo` VARCHAR(150) NOT NULL, -- Nombre completo del repartidor
  `telefono` CHAR(10) NOT NULL,            -- Teléfono de contacto (10 dígitos)
  `codigo_estado` CHAR(2) NOT NULL DEFAULT 'AC', -- Estatus operativo ('AC', 'IN')
  PRIMARY KEY (`id_repartidor`),
  INDEX `fk_repartidor_estado_idx` (`codigo_estado` ASC),
  CONSTRAINT `fk_repartidor_estado`
    FOREIGN KEY (`codigo_estado`)
    REFERENCES `estado` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- -----------------------------------------------------------------------------
-- SECCIÓN 3: PRODUCTOS, INSUMOS Y RECETAS
-- Definición de menús, materias primas, formulaciones y existencias por cocina.
-- -----------------------------------------------------------------------------

-- Catálogo de platillos ofrecidos por cada restaurante
CREATE TABLE IF NOT EXISTS `platillo` (
  `id_platillo` INT NOT NULL AUTO_INCREMENT,
  `id_restaurante` INT NOT NULL,           -- Marca propietaria del platillo
  `nombre` VARCHAR(150) NOT NULL,          -- Nombre del producto en menú
  `costo_venta` DECIMAL(10,2) NOT NULL DEFAULT 0.00, -- Precio de venta al público
  `codigo_categoria` CHAR(2) NOT NULL,     -- Categoría gastronómica
  `codigo_estado` CHAR(2) NOT NULL DEFAULT 'AC', -- Disponibilidad en menú
  PRIMARY KEY (`id_platillo`),
  INDEX `fk_platillo_restaurante_idx` (`id_restaurante` ASC),
  INDEX `fk_platillo_categoria_idx` (`codigo_categoria` ASC),
  INDEX `fk_platillo_estado_idx` (`codigo_estado` ASC),
  CONSTRAINT `fk_platillo_restaurante`
    FOREIGN KEY (`id_restaurante`)
    REFERENCES `restaurante` (`id_restaurante`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_platillo_categoria`
    FOREIGN KEY (`codigo_categoria`)
    REFERENCES `categoria` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_platillo_estado`
    FOREIGN KEY (`codigo_estado`)
    REFERENCES `estado` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- Materias primas o ingredientes base utilizados en las recetas
CREATE TABLE IF NOT EXISTS `insumo` (
  `id_insumo` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(100) NOT NULL,          -- Nombre del ingrediente
  `codigo_unidad_medida` CHAR(2) NOT NULL, -- Unidad en que se mide el insumo
  `costo_individual` DECIMAL(10,2) NULL,   -- Costo unitario de compra (opcional)
  PRIMARY KEY (`id_insumo`),
  INDEX `fk_insumo_unidad_idx` (`codigo_unidad_medida` ASC),
  CONSTRAINT `fk_insumo_unidad`
    FOREIGN KEY (`codigo_unidad_medida`)
    REFERENCES `unidad_medida` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- Tabla intermedia (N:M) que define los ingredientes y cantidades de cada platillo
CREATE TABLE IF NOT EXISTS `receta` (
  `id_platillo` INT NOT NULL,
  `id_insumo` INT NOT NULL,
  `cantidad_requerida` DECIMAL(10,3) NOT NULL, -- Permite hasta 3 decimales (ej. 0.150 kg)
  PRIMARY KEY (`id_platillo`, `id_insumo`), -- Un insumo aparece una sola vez por platillo
  INDEX `fk_receta_insumo_idx` (`id_insumo` ASC),
  CONSTRAINT `fk_receta_platillo`
    FOREIGN KEY (`id_platillo`)
    REFERENCES `platillo` (`id_platillo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_receta_insumo`
    FOREIGN KEY (`id_insumo`)
    REFERENCES `insumo` (`id_insumo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- Inventario físico disponible de cada insumo por sucursal
CREATE TABLE IF NOT EXISTS `sucursal_insumo_detalle` (
  `id_sucursal_insumo` INT NOT NULL AUTO_INCREMENT,
  `sucursal_id_sucursal` INT NOT NULL,     -- Sucursal dueña del stock
  `insumo_id_insumo` INT NOT NULL,         -- Insumo almacenado
  `cantidad_actual` DECIMAL(10,2) NOT NULL,-- Existencia actual disponible
  `estado_codigo` CHAR(2) NOT NULL DEFAULT 'AC',
  PRIMARY KEY (`id_sucursal_insumo`),
  -- Garantiza que no existan registros duplicados del mismo insumo en una sucursal
  UNIQUE INDEX `uq_sucursal_insumo` (`sucursal_id_sucursal` ASC, `insumo_id_insumo` ASC),
  INDEX `fk_sid_insumo_idx` (`insumo_id_insumo` ASC),
  INDEX `fk_sid_estado_idx` (`estado_codigo` ASC),
  CONSTRAINT `fk_sid_sucursal`
    FOREIGN KEY (`sucursal_id_sucursal`)
    REFERENCES `sucursal` (`id_sucursal`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_sid_insumo`
    FOREIGN KEY (`insumo_id_insumo`)
    REFERENCES `insumo` (`id_insumo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_sid_estado`
    FOREIGN KEY (`estado_codigo`)
    REFERENCES `estado` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- -----------------------------------------------------------------------------
-- SECCIÓN 4: PEDIDOS Y TRAZABILIDAD OPERATIVA
-- Flujo de órdenes, detalle vendido, reparto y auditoría de inventario usado.
-- -----------------------------------------------------------------------------

-- Registro maestro de cada pedido recibido; su numeración inicia en 1001
CREATE TABLE IF NOT EXISTS `pedido` (
  `id_pedido` BIGINT NOT NULL AUTO_INCREMENT,
  `codigo_plataforma` CHAR(2) NOT NULL,    -- Canal por el que entró el pedido
  `codigo_estado` CHAR(2) NOT NULL DEFAULT 'PE', -- Inicia como Pendiente ('PE')
  `hora_solicitud` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Fecha/hora de entrada
  `hora_aceptado` DATETIME NULL,           -- Momento en que cocina acepta la orden
  `hora_entrega` DATETIME NULL,            -- Momento en que llega al cliente final
  `sucursal_id_sucursal` INT NOT NULL,     -- Cocina encargada de prepararlo
  PRIMARY KEY (`id_pedido`),
  INDEX `fk_pedido_plataforma_idx` (`codigo_plataforma` ASC),
  INDEX `fk_pedido_estado_idx` (`codigo_estado` ASC),
  INDEX `fk_pedido_sucursal_idx` (`sucursal_id_sucursal` ASC),
  CONSTRAINT `fk_pedido_plataforma`
    FOREIGN KEY (`codigo_plataforma`)
    REFERENCES `plataforma` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedido_estado`
    FOREIGN KEY (`codigo_estado`)
    REFERENCES `estado` (`codigo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedido_sucursal`
    FOREIGN KEY (`sucursal_id_sucursal`)
    REFERENCES `sucursal` (`id_sucursal`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1001;

-- Detalle de platillos y cantidades solicitadas dentro de cada pedido
CREATE TABLE IF NOT EXISTS `detalle_pedido` (
  `id_pedido` BIGINT NOT NULL,
  `id_platillo` INT NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 1,       -- Número de unidades solicitadas
  PRIMARY KEY (`id_pedido`, `id_platillo`),
  INDEX `fk_dp_platillo_idx` (`id_platillo` ASC),
  CONSTRAINT `fk_dp_pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pedido` (`id_pedido`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_dp_platillo`
    FOREIGN KEY (`id_platillo`)
    REFERENCES `platillo` (`id_platillo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- Asignación logística de un repartidor a un pedido específico (relación 1:1 con pedido)
CREATE TABLE IF NOT EXISTS `asignacion_repartidor` (
  `folio` INT NOT NULL AUTO_INCREMENT,     -- Folio interno de envío
  `id_repartidor` BIGINT NOT NULL,         -- Repartidor asignado
  `id_pedido` BIGINT NOT NULL,             -- Pedido asignado
  `hora_salida` DATETIME NULL DEFAULT CURRENT_TIMESTAMP, -- Salida de cocina
  PRIMARY KEY (`folio`),
  UNIQUE INDEX `id_pedido_UNIQUE` (`id_pedido` ASC), -- Un pedido solo admite 1 repartidor
  INDEX `fk_ar_repartidor_idx` (`id_repartidor` ASC),
  CONSTRAINT `fk_ar_pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pedido` (`id_pedido`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_ar_repartidor`
    FOREIGN KEY (`id_repartidor`)
    REFERENCES `repartidor` (`id_repartidor`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB AUTO_INCREMENT = 1;

-- Bitácora histórica de consumo real de insumos por pedido y platillo
CREATE TABLE IF NOT EXISTS `detalle_pedido_insumo` (
  `id_pedido` BIGINT NOT NULL,
  `id_platillo` INT NOT NULL,
  `id_insumo` INT NOT NULL,
  `cantidad_consumida` DECIMAL(10,3) NOT NULL, -- Total gastado: cantidad * receta
  `sucursal_insumo_detalle_cantidad` DECIMAL(10,2) NOT NULL, -- Snapshot del stock en sucursal
  PRIMARY KEY (`id_pedido`, `id_platillo`, `id_insumo`),
  INDEX `fk_dpi_platillo_idx` (`id_platillo` ASC),
  INDEX `fk_dpi_insumo_idx` (`id_insumo` ASC),
  CONSTRAINT `fk_dpi_pedido`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pedido` (`id_pedido`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_dpi_platillo`
    FOREIGN KEY (`id_platillo`)
    REFERENCES `platillo` (`id_platillo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_dpi_insumo`
    FOREIGN KEY (`id_insumo`)
    REFERENCES `insumo` (`id_insumo`)
    ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- Restaura los modos y validaciones originales de MySQL
SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
