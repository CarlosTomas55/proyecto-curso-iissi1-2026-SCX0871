
DELIMITER //

CREATE OR REPLACE TRIGGER rn01_capacidad_maxima_insert BEFORE INSERT ON obrasarte
FOR EACH ROW
BEGIN
    DECLARE v_obras_actuales INT;
    DECLARE v_capacidad_max INT;

    IF NEW.almacenId IS NOT NULL THEN    
        SELECT COUNT(*) INTO v_obras_actuales
        FROM obrasarte
        WHERE obrasarte.almacenId = NEW.almacenId;
        SELECT almacenes.capacidad INTO v_capacidad_max
        FROM almacenes
        WHERE almacenes.id = NEW.almacenId;
        IF(v_obras_actuales + 1) > v_capacidad_max THEN
      		SIGNAL SQLSTATE '45000'
      		SET MESSAGE_TEXT = 'ERROR EN RN-01, EL ALMACEN ESTÁ LLENO (NO SE PUEDE SUPERAR LA CAPACIDAD MÁXIMA DEL ALMACÉN)';
         END IF;
    END IF;
END //

CREATE OR REPLACE TRIGGER rn01_capacidad_maxima_update BEFORE UPDATE ON obrasarte
FOR EACH ROW
BEGIN
    DECLARE v_obras_actuales INT;
    DECLARE v_capacidad_max INT;

    IF NEW.almacenId IS NOT NULL AND NOT(NEW.almacenId <=> OLD.almacenId) THEN    
        SELECT COUNT(*) INTO v_obras_actuales
        FROM obrasarte
        WHERE obrasarte.almacenId = NEW.almacenId;
        SELECT almacenes.capacidad INTO v_capacidad_max
        FROM almacenes
        WHERE almacenes.id = NEW.almacenId;
        IF(v_obras_actuales + 1) > v_capacidad_max THEN
      		SIGNAL SQLSTATE '45000'
      		SET MESSAGE_TEXT = 'ERROR EN RN-01, EL ALMACEN ESTÁ LLENO (NO SE PUEDE SUPERAR LA CAPACIDAD MÁXIMA DEL ALMACÉN)';
         END IF;
    END IF;
END //

CREATE OR REPLACE TRIGGER rn01_reducir_capacidad_almacen BEFORE UPDATE ON almacenes
FOR EACH ROW
BEGIN
    DECLARE v_obras_actuales INT;

    IF NEW.capacidad < OLD.capacidad THEN
        SELECT COUNT(*) INTO v_obras_actuales
        FROM obrasarte
        WHERE obrasarte.almacenId = NEW.id;
        IF v_obras_actuales > NEW.capacidad THEN
      		SIGNAL SQLSTATE '45000'
      		SET MESSAGE_TEXT = 'ERROR EN RN-01, EL ALMACEN ESTÁ LLENO (NO SE PUEDE SUPERAR LA CAPACIDAD MÁXIMA DEL ALMACÉN)';
         END IF;
    END IF;
END //
 
CREATE OR REPLACE TRIGGER rn02_ubicacion_insert BEFORE INSERT ON obrasarte
FOR EACH ROW
BEGIN
	IF NEW.almacenId IS NOT NULL AND NEW.galeriaId IS NOT NULL THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'ERROR EN RN-02, UNA OBRA DE ARTE NO PUEDE ESTAR EN UNA GALERÍA Y EN UN ALMACÉN A LA VEZ';
	END IF;
END //

CREATE OR REPLACE TRIGGER rn02_ubicacion_update BEFORE UPDATE ON obrasarte
FOR EACH ROW
BEGIN
	IF NEW.almacenId IS NOT NULL AND NEW.galeriaId IS NOT NULL THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'ERROR EN RN-02, UNA OBRA DE ARTE NO PUEDE ESTAR EN UNA GALERÍA Y EN UN ALMACÉN A LA VEZ';
	END IF;
END //

CREATE OR REPLACE TRIGGER rn04_precio_mayor_mitad_anterior_puja_insert BEFORE INSERT ON pujas
FOR EACH ROW
BEGIN
	DECLARE v_ultima_puja DECIMAL(10,2);
	SELECT MAX(pujas.precio) INTO v_ultima_puja
	FROM pujas
	WHERE pujas.obraArteId = NEW.obraArteId;
	IF v_ultima_puja IS NOT NULL AND NEW.precio <= (v_ultima_puja/2 + v_ultima_puja) THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'ERROR EN RN-04, LA PUJA DEBE SER MAYOR A LA ANTERIOR MÁS LA MITAD DE LA ANTERIOR';
	END IF;
END //

CREATE OR REPLACE TRIGGER rn04_precio_mayor_mitad_anterior_puja_update BEFORE UPDATE ON pujas
FOR EACH ROW
BEGIN
	DECLARE v_ultima_puja DECIMAL(10,2);
	IF NEW.precio != OLD.precio OR NEW.obraArteId != OLD.obraArteId THEN
		SELECT MAX(pujas.precio) INTO v_ultima_puja
		FROM pujas
		WHERE pujas.obraArteId = NEW.obraArteId AND pujas.id != NEW.id;
		
		IF v_ultima_puja IS NOT NULL AND NEW.precio <= (v_ultima_puja/2 + v_ultima_puja) THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'ERROR EN RN-04, LA PUJA DEBE SER MAYOR A LA ANTERIOR MÁS LA MITAD DE LA ANTERIOR';
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER rn05_mayor_que_precio_minimo_insert BEFORE INSERT ON pujas
FOR EACH ROW
BEGIN
	DECLARE v_precio_minimo DECIMAL(10,2);
	DECLARE v_subasta_id INT;
	
	SELECT obrasarte.subastaId INTO v_subasta_id
	FROM obrasarte
	WHERE obrasarte.id = NEW.obraArteId;
	
	IF v_subasta_id IS NOT NULL THEN
		SELECT subastas.precioMinimo INTO v_precio_minimo
		FROM subastas
		WHERE subastas.id = v_subasta_id;
		
		IF NEW.precio < v_precio_minimo THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'ERROR EN RN-05, EL PRECIO DE LA PUJA DEBE SUPERAR EL PRECIO MÍNIMO DE LA SUBASTA';
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER rn05_mayor_que_precio_minimo_update BEFORE UPDATE ON pujas
FOR EACH ROW
BEGIN
    DECLARE v_precio_minimo DECIMAL(10,2);
    DECLARE v_subasta_id INT;

    IF NEW.precio != OLD.precio OR NEW.obraArteId != OLD.obraArteId THEN
        SELECT subastaId INTO v_subasta_id
        FROM obrasarte
        WHERE id = NEW.obraArteId;

        IF v_subasta_id IS NOT NULL THEN
            SELECT precioMinimo INTO v_precio_minimo
            FROM subastas
            WHERE id = v_subasta_id;

            IF NEW.precio < v_precio_minimo THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'ERROR EN RN-05: EL PRECIO DE LA PUJA DEBE SUPERAR EL PRECIO MÍNIMO DE LA SUBASTA';
            END IF;
        END IF;
    END IF;
END //

CREATE OR REPLACE TRIGGER rn06_subasta_almacen_insert BEFORE INSERT ON obrasarte
FOR EACH ROW
BEGIN
    IF NEW.subastaId IS NOT NULL AND NEW.almacenId IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR EN RN-06: UNA OBRA SOLO PUEDE PARTICIPAR EN UNA SUBASTA SI SE ENCUENTRA EN UN ALMACÉN';
    END IF;
END //

CREATE OR REPLACE TRIGGER rn06_subasta_almacen_update BEFORE UPDATE ON obrasarte
FOR EACH ROW
BEGIN
    IF NEW.subastaId IS NOT NULL AND NEW.almacenId IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR EN RN-06: UNA OBRA SOLO PUEDE PARTICIPAR EN UNA SUBASTA SI SE ENCUENTRA EN UN ALMACÉN';
    END IF;
END //

DELIMITER ; 
