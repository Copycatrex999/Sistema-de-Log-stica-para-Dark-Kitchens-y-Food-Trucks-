SELECT 
    p.id_pedido,
    s.nombre AS sucursal,
    pl.nombre AS plataforma,
    e.nombre AS estado,
    SUM(dp.cantidad * pt.costo_venta) AS total_venta,
    COALESCE(r.nombre_completo, 'Sin asignar') AS repartidor
FROM pedido p
JOIN sucursal s ON p.sucursal_id_sucursal = s.id_sucursal
JOIN plataforma pl ON p.codigo_plataforma = pl.codigo
JOIN estado e ON p.codigo_estado = e.codigo
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
JOIN platillo pt ON dp.id_platillo = pt.id_platillo
LEFT JOIN asignacion_repartidor ar ON p.id_pedido = ar.id_pedido
LEFT JOIN repartidor r ON ar.id_repartidor = r.id_repartidor
GROUP BY p.id_pedido, s.nombre, pl.nombre, e.nombre, r.nombre_completo
ORDER BY p.id_pedido;
