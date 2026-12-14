-- 1) Todas las obras con su ubicación y subasta (LEFT JOIN porque pueden ser NULL)
SELECT o.id, o.titulo, o.tipo,
       a.nombre AS almacen,
       g.nombre AS galeria,
       o.subastaId
FROM ObrasArte o
LEFT JOIN Almacenes a ON o.almacenId = a.id
LEFT JOIN Galerias  g ON o.galeriaId = g.id
ORDER BY o.id;

-- 2) Número de obras por tipo
SELECT tipo, COUNT(*) AS total
FROM ObrasArte
GROUP BY tipo;

-- 3) Almacenes con su empleado gestor
SELECT a.nombre AS almacen, a.ubicacion, u.email AS gestor, e.salario
FROM Almacenes a
LEFT JOIN Empleados e ON a.empleadoId = e.id
LEFT JOIN Usuarios  u ON e.usuarioId = u.id;

-- 4) Visitantes con edad y datos de acceso
SELECT v.nombre, u.email, fn_edad_visitante(v.id) AS edad
FROM Visitantes v
JOIN Usuarios u ON v.usuarioId = u.id;
