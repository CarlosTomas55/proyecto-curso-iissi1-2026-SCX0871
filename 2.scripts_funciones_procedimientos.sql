DELIMITER //

-- 1) RN-1: número de obras que hay ahora mismo en un almacén
DROP FUNCTION IF EXISTS fn_obras_en_almacen//
CREATE FUNCTION fn_obras_en_almacen(p_almacenId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_total INT DEFAULT 0;

	SELECT COUNT(*) INTO v_total
	FROM ObrasArte
	WHERE ObrasArte.almacenId = p_almacenId;

	RETURN v_total;
END//

-- 2) RN-1: ¿le caben más obras al almacén? (1 = sí, 0 = no)
DROP FUNCTION IF EXISTS fn_almacen_tiene_espacio//
CREATE FUNCTION fn_almacen_tiene_espacio(p_almacenId INT)
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_capacidad INT DEFAULT NULL;

	SELECT Almacenes.capacidad INTO v_capacidad
	FROM Almacenes
	WHERE Almacenes.id = p_almacenId;

	IF v_capacidad IS NULL THEN
		RETURN 0; -- el almacén no existe
	END IF;

	RETURN fn_obras_en_almacen(p_almacenId) < v_capacidad;
END//

-- 3) Precio de la última puja de una obra (NULL si no tiene pujas)
DROP FUNCTION IF EXISTS fn_ultima_puja//
CREATE FUNCTION fn_ultima_puja(p_obraArteId INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
	DECLARE v_precio DECIMAL(10,2) DEFAULT NULL;

	SELECT Pujas.precio INTO v_precio
	FROM Pujas
	WHERE Pujas.obraArteId = p_obraArteId
	ORDER BY Pujas.fecha DESC, Pujas.id DESC
	LIMIT 1;

	RETURN v_precio;
END//

-- 4) Precio mínimo de la subasta en la que se vende la obra (NULL si no está en subasta)
DROP FUNCTION IF EXISTS fn_precio_minimo_subasta//
CREATE FUNCTION fn_precio_minimo_subasta(p_obraArteId INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
	DECLARE v_minimo DECIMAL(10,2) DEFAULT NULL;

	SELECT Subastas.precioMinimo INTO v_minimo
	FROM ObrasArte
	JOIN Subastas ON ObrasArte.subastaId = Subastas.id
	WHERE ObrasArte.id = p_obraArteId;

	RETURN v_minimo;
END//

-- 5) RN-4 y RN-5: ¿es válido este precio para una nueva puja? (1 = sí, 0 = no)
DROP FUNCTION IF EXISTS fn_puja_valida//
CREATE FUNCTION fn_puja_valida(p_obraArteId INT, p_precio DECIMAL(10,2))
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_minimo DECIMAL(10,2) DEFAULT NULL;
	DECLARE v_anterior DECIMAL(10,2) DEFAULT NULL;

	SET v_minimo = fn_precio_minimo_subasta(p_obraArteId);
	SET v_anterior = fn_ultima_puja(p_obraArteId);

	-- La obra no está en ninguna subasta: no se puede pujar
	IF v_minimo IS NULL THEN
		RETURN 0;
	END IF;

	-- RN-5: debe superar el mínimo de la subasta
	IF p_precio <= v_minimo THEN
		RETURN 0;
	END IF;

	-- RN-4: debe ser mayor a la mitad de la puja anterior
	IF v_anterior IS NOT NULL AND p_precio <= v_anterior / 2 THEN
		RETURN 0;
	END IF;

	RETURN 1;
END//

-- 6) ¿La subasta está activa hoy? (1 = sí, 0 = no)
DROP FUNCTION IF EXISTS fn_subasta_activa//
CREATE FUNCTION fn_subasta_activa(p_subastaId INT)
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_activa TINYINT DEFAULT 0;

	SELECT CURDATE() BETWEEN Subastas.fechaInicio AND Subastas.fechaFin INTO v_activa
	FROM Subastas
	WHERE Subastas.id = p_subastaId;

	RETURN IFNULL(v_activa, 0);
END//

-- 7) Edad actual de un visitante
DROP FUNCTION IF EXISTS fn_edad_visitante//
CREATE FUNCTION fn_edad_visitante(p_visitanteId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_edad INT DEFAULT NULL;

	SELECT TIMESTAMPDIFF(YEAR, Visitantes.fechaNacimiento, CURDATE()) INTO v_edad
	FROM Visitantes
	WHERE Visitantes.id = p_visitanteId;

	RETURN v_edad;
END//

-- 8) Número de obras que expone una galería
DROP FUNCTION IF EXISTS fn_obras_en_galeria//
CREATE FUNCTION fn_obras_en_galeria(p_galeriaId INT)
RETURNS INT
READS SQL DATA
BEGIN
	DECLARE v_total INT DEFAULT 0;

	SELECT COUNT(*) INTO v_total
	FROM ObrasArte
	WHERE ObrasArte.galeriaId = p_galeriaId;

	RETURN v_total;
END//

DELIMITER ;

DELIMITER //

-- Alta de empleado (Usuarios + Empleados)
DROP PROCEDURE IF EXISTS registrar_empleado//
CREATE PROCEDURE registrar_empleado(
	IN p_email VARCHAR(255),
	IN p_contrasena VARCHAR(255),
	IN p_salario DECIMAL(10,2)
)
BEGIN
	DECLARE v_usuarioId INT;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	START TRANSACTION;

	IF p_salario IS NULL OR p_salario < 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El salario no es válido.';
	END IF;

	INSERT INTO Usuarios (email, contraseña)
	VALUES (p_email, p_contrasena);

	SET v_usuarioId = LAST_INSERT_ID();

	INSERT INTO Empleados (salario, usuarioId)
	VALUES (p_salario, v_usuarioId);

	COMMIT;
END//

-- Alta de obra de arte, opcionalmente guardándola en un almacén (RN-1)
DROP PROCEDURE IF EXISTS registrar_obra//
CREATE PROCEDURE registrar_obra(
	IN p_titulo VARCHAR(255),
	IN p_fechaCreacion DATE,
	IN p_tipo VARCHAR(20),
	IN p_almacenId INT -- puede ser NULL
)
BEGIN
	DECLARE v_almacenId INT DEFAULT NULL;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	START TRANSACTION;

	IF p_almacenId IS NOT NULL THEN
		-- Bloqueamos el almacén para que dos altas simultáneas no superen la capacidad
		SELECT Almacenes.id INTO v_almacenId
		FROM Almacenes
		WHERE Almacenes.id = p_almacenId
		FOR UPDATE;

		IF v_almacenId IS NULL THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén no existe.';
		END IF;

		IF fn_almacen_tiene_espacio(p_almacenId) = 0 THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén ha alcanzado su capacidad máxima.';
		END IF;
	END IF;

	INSERT INTO ObrasArte (titulo, fechaCreacion, tipo, almacenId)
	VALUES (p_titulo, p_fechaCreacion, p_tipo, p_almacenId);

	COMMIT;
END//

-- Guardar una obra en un almacén (RN-1 y RN-2)
DROP PROCEDURE IF EXISTS guardar_obra_en_almacen//
CREATE PROCEDURE guardar_obra_en_almacen(
	IN p_obraArteId INT,
	IN p_almacenId INT
)
BEGIN
	DECLARE v_obraId INT DEFAULT NULL;
	DECLARE v_galeriaId INT DEFAULT NULL;
	DECLARE v_almacenId INT DEFAULT NULL;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	START TRANSACTION;

	SELECT ObrasArte.id, ObrasArte.galeriaId INTO v_obraId, v_galeriaId
	FROM ObrasArte
	WHERE ObrasArte.id = p_obraArteId
	FOR UPDATE;

	IF v_obraId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La obra no existe.';
	END IF;

	-- RN-2: no puede estar a la vez en un almacén y en una galería
	IF v_galeriaId IS NOT NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La obra está en una galería: retírela antes de guardarla en un almacén.';
	END IF;

	SELECT Almacenes.id INTO v_almacenId
	FROM Almacenes
	WHERE Almacenes.id = p_almacenId
	FOR UPDATE;

	IF v_almacenId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén no existe.';
	END IF;

	-- RN-1: capacidad
	IF fn_almacen_tiene_espacio(p_almacenId) = 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén ha alcanzado su capacidad máxima.';
	END IF;

	UPDATE ObrasArte
	SET ObrasArte.almacenId = p_almacenId
	WHERE ObrasArte.id = p_obraArteId;

	COMMIT;
END//

-- Poner una obra en subasta
DROP PROCEDURE IF EXISTS asignar_obra_a_subasta//
CREATE PROCEDURE asignar_obra_a_subasta(
	IN p_obraArteId INT,
	IN p_subastaId INT
)
BEGIN
	DECLARE v_obraId INT DEFAULT NULL;
	DECLARE v_subastaId INT DEFAULT NULL;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	START TRANSACTION;

	SELECT ObrasArte.id INTO v_obraId
	FROM ObrasArte
	WHERE ObrasArte.id = p_obraArteId
	FOR UPDATE;

	IF v_obraId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La obra no existe.';
	END IF;

	SELECT Subastas.id INTO v_subastaId
	FROM Subastas
	WHERE Subastas.id = p_subastaId;

	IF v_subastaId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La subasta no existe.';
	END IF;

	UPDATE ObrasArte
	SET ObrasArte.subastaId = p_subastaId
	WHERE ObrasArte.id = p_obraArteId;

	COMMIT;
END//

-- Asignar un almacén a un empleado (relación "Gestiona")
DROP PROCEDURE IF EXISTS asignar_almacen_a_empleado//
CREATE PROCEDURE asignar_almacen_a_empleado(
	IN p_almacenId INT,
	IN p_empleadoId INT
)
BEGIN
	DECLARE v_almacenId INT DEFAULT NULL;
	DECLARE v_empleadoId INT DEFAULT NULL;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	START TRANSACTION;

	SELECT Almacenes.id INTO v_almacenId
	FROM Almacenes
	WHERE Almacenes.id = p_almacenId
	FOR UPDATE;

	IF v_almacenId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El almacén no existe.';
	END IF;

	SELECT Empleados.id INTO v_empleadoId
	FROM Empleados
	WHERE Empleados.id = p_empleadoId;

	IF v_empleadoId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado no existe.';
	END IF;

	UPDATE Almacenes
	SET Almacenes.empleadoId = p_empleadoId
	WHERE Almacenes.id = p_almacenId;

	COMMIT;
END//


