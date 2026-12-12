INSERT INTO usuarios (email, contraseña) VALUES ('visitante1@gmail.com','password123'),
('visitante2@gmail.com','password123'),
('empleado1@gmail.com','password123'),
('empleado2@gmail.com','password123');

INSERT INTO empleados (salario, usuarioId) VALUES (12000.00, 3);
INSERT INTO empleados (salario, usuarioId) VALUES (24000.00, 4);

INSERT INTO visitantes (nombre, fechaNacimiento, usuarioId) VALUES ('Visitante uno','2005-02-16',1),
('Visitante dos', '2008-05-22', 2);

INSERT INTO Almacenes (nombre, ubicacion, capacidad, empleadoId) VALUES
('Almacen Norte', 'Madrid', 2, 1),
('Almacen Sur', 'Sevilla', 3, 2);

INSERT INTO Galerias (nombre, ubicacion, fechaExposicion, tipo) VALUES
('Galeria de Pintura', 'Madrid', '2026-11-01', 'Cuadro'),
('Galeria de Escultura', 'Barcelona', '2026-11-15', 'Escultura');

INSERT INTO Subastas (fechaInicio, fechaFin, precioMinimo) VALUES
('2026-12-01', '2026-12-31', 5000.00),
('2026-12-10', '2027-01-10', 3000.00);

INSERT INTO ObrasArte (titulo, fechaCreacion, tipo, almacenId, galeriaId, subastaId) VALUES
('La Gioconda','1954-06-10', 'Cuadro',NULL,1,NULL),
('La noche estrellada','1947-01-20', 'Cuadro',NULL,1,NULL),
('La ultima cena','1824-12-01', 'Cuadro',1,NULL,1),
('El David','1754-06-10', 'Escultura',NULL,2,NULL),
('La Piedad','1875-05-30', 'Escultura',2,NULL,2),
('El Discobolo','1975-11-26', 'Escultura',2,NULL, NULL);

INSERT INTO Pujas (precio, fecha, obraArteId, visitanteId) VALUES
(5500.00, '2026-12-02 10:00:00', 3, 1),
(6000.00, '2026-12-03 12:30:00', 3, 2),
(7000.00, '2026-12-05 09:15:00', 3, 1),
(3500.00, '2026-12-11 16:00:00', 5, 2),
(4000.00, '2026-12-12 11:45:00', 5, 1);
