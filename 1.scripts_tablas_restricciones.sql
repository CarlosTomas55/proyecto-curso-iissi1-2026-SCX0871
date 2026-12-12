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
    contraseña VARCHAR(255) NOT NULL
);

CREATE OR REPLACE TABLE Empleados(
    id INT PRIMARY KEY AUTO_INCREMENT,
    salario DECIMAL(10,2) NOT NULL,
    usuarioId INT NOT NULL UNIQUE,
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE OR REPLACE TABLE Visitantes(
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    fechaNacimiento DATE NOT NULL,
    usuarioId INT NOT NULL UNIQUE,
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE OR REPLACE TABLE Almacenes(
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    ubicacion VARCHAR(255) NOT NULL,
    capacidad INT NOT NULL CHECK (capacidad > 0),
    empleadoId INT NULL,
    FOREIGN KEY (empleadoId) REFERENCES Empleados(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);

CREATE OR REPLACE TABLE Galerias(
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    ubicacion VARCHAR(255) NOT NULL,
    fechaExposicion DATE,
    tipo ENUM('Cuadro','Escultura') NOT NULL,
    UNIQUE (id, tipo)
);

CREATE OR REPLACE TABLE Subastas(
    id INT PRIMARY KEY AUTO_INCREMENT,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    precioMinimo DECIMAL(10,2) NOT NULL,
    CHECK (fechaFin >= fechaInicio)
);

CREATE OR REPLACE TABLE ObrasArte(
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(255) NOT NULL,
    fechaCreacion DATE NOT NULL,
    tipo ENUM('Cuadro','Escultura') NOT NULL,
    almacenId INT NULL,
    galeriaId INT NULL,
    subastaId INT NULL,
    FOREIGN KEY (almacenId) REFERENCES Almacenes(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    -- RN-3: la galería debe ser del mismo tipo que la obra
    FOREIGN KEY (galeriaId, tipo) REFERENCES Galerias(id, tipo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (subastaId) REFERENCES Subastas(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);

CREATE OR REPLACE TABLE Pujas(
    id INT PRIMARY KEY AUTO_INCREMENT,
    precio DECIMAL(10,2) NOT NULL,
    fecha DATETIME NOT NULL,
    obraArteId INT NOT NULL,
    visitanteId INT NOT NULL,
    FOREIGN KEY (obraArteId) REFERENCES ObrasArte(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (visitanteId) REFERENCES Visitantes(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (visitanteId, obraArteId, fecha)
);
