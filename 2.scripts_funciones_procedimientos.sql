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
