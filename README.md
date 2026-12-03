# Título Proyecto

## Miembros del grupo LX-XXX-X (sustituir)

1. Apellidos, Nombre
1. Apellidos, Nombre
1. Apellidos, Nombre
1. Apellidos, Nombre

## 1. Introducción al problema

- Descripción del problema para poner en contexto el proyecto, incluyendo información sobre los clientes y usuarios, la situación actual, problemas, expectativas, etc. Se valorará la presencia de información multimedia (fotos, gráficos, documentos escaneados, etc.).

## 2. Glosario de términos

- Términos específicos del dominio del problema, ordenados alfabéticamente. Se valorará la presencia de información multimedia.

## 3. Visión general del sistema

### 3.1. Requisitos generales

### 3.2. Usuarios del sistema

## 4. Catálogo de requisitos

### 4.1. Requisitos funcionales

#### R.F.01. Título requisito funcional

Como [tipo de usuario]
quiero [servicio]
para [razón]

**Prueba de aceptación**
- Descripción de la primera comprobación a realizar
- Descripción de la segunda comprobación a realizar
- Se debe aplicar la regla de negocio R.N.XX.
- ...

#### 4.1.1. Requisitos de información

##### R.I.01. Título requisito de información

Como [tipo de usuario]
quiero [servicio]
para [razón]

**Prueba de aceptación**
- Descripción de la primera comprobación a realizar
- Descripción de la segunda comprobación a realizar
- ...

#### 4.1.2. Reglas de negocio

##### R.N.01. Título regla negocio

Descripción de la regla de negocio.

### 4.2. Mapa de historias de usuario (opcional)

### 4.3. Requisitos no funcionales (opcional)

**R.N.F. 01. Título requisito no funcional**
Como [tipo de usuario]
quiero [servicio]
para [razón]

-- fin entregable 1 --

## 5. Modelo conceptual

### 5.1. Diagramas de clases UML

- con restricciones.

### 5.2. Escenarios de prueba

- con descripción textual y diagrama de objetos UML.

## 6. Matrices de trazabilidad

- Matriz de trazabilidad entre los elementos del modelo conceptual y los requisitos.

|       | EntidadX   | AsociaciónX  | RestricciónX  | Entidad2 ...   | 
|:------|:-----------|:-----------|:-----------|:-----------|
| RI-1  | X          | X          | X          | X          |
| RI-2  |            | X          |            | X          |
| RF-1  |            | X          |            | X          |
| RF-2  | X          |            | X          | X          |
| RN-1  |            | X          |            |            |
| RN-2  | X          | X          | X          |            |
| ...   |            |            |            |            |

-- fin entregable 2 --

## 7. Modelo relacional en 3FN

- Relaciones obtenidas al aplicar la transformación del modelo conceptual.

### 7.1.  Justificación de la estrategia de transformación de jerarquías

- si se identificaron jerarquías en el MC.


### 8. Matriz de trazabilidad MC/SQL (opcional):

- Restricciones sobre el MC / Elementos del modelo tecnológico (SQL) (Triggers, checks, etc.)
- Incluir Reglas de negocio — Constraints/Triggers en las matrices de trazabilidad para el entregable 3

|       | EntidadX   | AsociaciónX  | RestricciónX  | Entidad2 ...   | 
|:-------|:-------|:-------|:-------|:-------|
| TABLA-1 |        |        |        |        |
| TABLA-2 |        |        |        |        |
| TABLA-3 |        |        |        |        |
| TABLA-4 |        |        |        |        |
| TRIG-1 |        |        |        |        |
| TRIG-2 | X      | X      |        | X      |
| TRIG-3 |        | X      |        | X      |
| TRIG-4 |        |        | X      |        |
| CONST-1 |        |        |        |        |
| CONST-2 | X      | X      |        | X      |
| CONST-3 |        | X      |        | X      |
| CONST-4 |        |        | X      |        |

Se consideran todo tipo de constraints declarativas (aquellas definidas durante el CREATE TABLE).
-- fin entregable 3 --
### 9.Creación de tabla y restricciones.
-Creación de tablas: 
DROP TABLE IF EXISTS Usuarios;
DROP TABLE IF EXISTS Empleados;
DROP TABLE IF EXISTS Visitantes;
DROP TABLE IF EXISTS ObrasArte;
DROP TABLE IF EXISTS Almacenes;
DROP TABLE IF EXISTS Galerias;
DROP TABLE IF EXISTS Subastas;
DROP TABLE IF EXISTS Pujas; 


CREATE OR REPLACE TABLE Usuarios( 
	id INT PRIMARY KEY AUTO_INCREMENT, 
	email VARCHAR(255) UNIQUE NOT NULL,
	contraseña VARCHAR(255) UNIQUE NOT NULL
	); 
	
CREATE OR REPLACE TABLE Empleados( 
	id INT PRIMARY KEY AUTO_INCREMENT,
	salario DECIMAL(10,2) NOT NULL,
	usuarioId INT NOT NULL,
	FOREIGN KEY(usuarioId) REFERENCES Usuarios(id)
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
	); 

CREATE OR REPLACE TABLE Visitantes(
	id INT PRIMARY KEY AUTO_INCREMENT, 
	nombre VARCHAR(255) NOT NULL,
	fechaNacimiento DATE NOT NULL,
	usuarioId INT NOT NULL,
	FOREIGN KEY(usuarioId) REFERENCES Usuarios(id)
		ON DELETE CASCADE 
		ON UPDATE CASCADE
	); 
	
CREATE OR REPLACE TABLE ObrasArte(
	id INT PRIMARY KEY AUTO_INCREMENT, 
	fechaCreacion DATE NOT NULL,
	tipo ENUM ('Cuadro','Escultura') NOT NULL
	);
	
CREATE OR REPLACE TABLE Almacenes( 
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL,
	ubicacion VARCHAR(255) NOT NULL,
	capacidad INT NOT NULL, 
	obraArteId INT NOT NULL,
	FOREIGN KEY(obraArteId) REFERENCES ObrasArte(id)
		ON UPDATE CASCADE 
		ON DELETE CASCADE 
	); 
	
CREATE OR REPLACE TABLE Galerias( 
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL,
	ubicacion VARCHAR(255) NOT NULL,
	fechaExposicion DATE,
	tipo ENUM('Cuadro','Escultura') NOT NULL,
	obraArteId INT NOT NULL,
	FOREIGN KEY(obraArteId) REFERENCES ObrasArte(id) 
		ON UPDATE CASCADE 
		ON DELETE CASCADE 
	); 
	
CREATE OR REPLACE TABLE Subastas( 
	id INT PRIMARY KEY AUTO_INCREMENT,
	fechaInicio DATE,
	fechaFin DATE,
	precioMinimo INT NOT NULL, 
	obraArteId INT NOT NULL,
	FOREIGN KEY(obraArteId) REFERENCES ObrasArte(id) 
		ON UPDATE CASCADE 
		ON DELETE CASCADE 
	); 
	
CREATE OR REPLACE  TABLE Pujas( 
	id INT PRIMARY KEY AUTO_INCREMENT,
	precio INT NOT NULL, 
	fecha DATE NOT NULL,
	obraArteId INT NOT NULL,
	visitanteId INT NOT NULL,
	FOREIGN KEY(obraArteId) REFERENCES ObrasArte(id)
		ON UPDATE CASCADE 
		ON DELETE CASCADE,
	FOREIGN KEY(visitanteId) REFERENCES Visitantes(id) 
		ON UPDATE CASCADE 
		ON DELETE CASCADE 
	); 

## Referencias


