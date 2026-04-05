-- =============================================================
-- Schema: Sistema de Gestión de Logística
-- Base: DER original de Agustín Passalacqua
-- Mejoras aplicadas:
--   - Tipos de dato INT en lugar de TINYINT (escalabilidad)
--   - PK compuesta en Distancias
--   - Tabla de Clientes
--   - Tabla de Asignaciones (Operador <-> Camioneta flexible)
--   - Estado de servicio en Cronogramas
--   - Campos de auditoría (created_at, updated_at)
--   - Corrección de typo Id_Serivcio -> Id_Servicio
-- =============================================================

-- -------------------------------------------------------------
-- Zonas
-- -------------------------------------------------------------
CREATE TABLE Zonas (
    Id          INT PRIMARY KEY AUTO_INCREMENT,
    Descripcion VARCHAR(255) NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -------------------------------------------------------------
-- Salones (sucursales / puntos de operación)
-- -------------------------------------------------------------
CREATE TABLE Salones (
    Id         INT PRIMARY KEY AUTO_INCREMENT,
    Nombre     VARCHAR(255) NOT NULL,
    Direccion  VARCHAR(255) NOT NULL,
    Contacto   VARCHAR(255),
    Id_Zona    INT          NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT FK_Salones_Zona FOREIGN KEY (Id_Zona) REFERENCES Zonas(Id)
);

-- -------------------------------------------------------------
-- Distancias entre salones
-- PK compuesta (Id_Salon_A, Id_Salon_B)
-- -------------------------------------------------------------
CREATE TABLE Distancias (
    Id_Salon_A       INT   NOT NULL,
    Id_Salon_B       INT   NOT NULL,
    KM               FLOAT NOT NULL,
    Tiempo_Estimado  INT   COMMENT 'Tiempo estimado en minutos',

    PRIMARY KEY (Id_Salon_A, Id_Salon_B),

    CONSTRAINT FK_Distancias_SalonA FOREIGN KEY (Id_Salon_A) REFERENCES Salones(Id),
    CONSTRAINT FK_Distancias_SalonB FOREIGN KEY (Id_Salon_B) REFERENCES Salones(Id)
);

-- -------------------------------------------------------------
-- Camionetas (vehículos)
-- -------------------------------------------------------------
CREATE TABLE Camionetas (
    Id         INT PRIMARY KEY AUTO_INCREMENT,
    Patente    VARCHAR(20)  NOT NULL UNIQUE,
    Marca      VARCHAR(100) NOT NULL,
    Modelo     VARCHAR(100) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -------------------------------------------------------------
-- Operadores (conductores)
-- Ya no tiene FK directa a Camionetas; la relación es
-- flexible a través de la tabla Asignaciones.
-- -------------------------------------------------------------
CREATE TABLE Operadores (
    Id         INT PRIMARY KEY AUTO_INCREMENT,
    Nombre     VARCHAR(100) NOT NULL,
    Apellido   VARCHAR(100) NOT NULL,
    Contacto   VARCHAR(255),
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -------------------------------------------------------------
-- Asignaciones (Operador <-> Camioneta, con rango de fechas)
-- Permite rotación de vehículos e historial.
-- -------------------------------------------------------------
CREATE TABLE Asignaciones (
    Id            INT PRIMARY KEY AUTO_INCREMENT,
    Id_Operador   INT      NOT NULL,
    Id_Camioneta  INT      NOT NULL,
    Fecha_Inicio  DATE     NOT NULL,
    Fecha_Fin     DATE     COMMENT 'NULL = asignación activa',
    created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT FK_Asignaciones_Operador  FOREIGN KEY (Id_Operador)  REFERENCES Operadores(Id),
    CONSTRAINT FK_Asignaciones_Camioneta FOREIGN KEY (Id_Camioneta) REFERENCES Camionetas(Id)
);

-- -------------------------------------------------------------
-- Unidades
-- -------------------------------------------------------------
CREATE TABLE Unidades (
    Id          INT PRIMARY KEY AUTO_INCREMENT,
    Descripcion VARCHAR(255) NOT NULL,
    Estado      BOOLEAN      NOT NULL DEFAULT TRUE COMMENT 'TRUE = activa, FALSE = inactiva',
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -------------------------------------------------------------
-- Servicios
-- Se quitó Id_Operador; el operador se asigna en Cronogramas.
-- -------------------------------------------------------------
CREATE TABLE Servicios (
    Id          INT PRIMARY KEY AUTO_INCREMENT,
    Descripcion VARCHAR(255) NOT NULL,
    Id_Unidad   INT          NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT FK_Servicios_Unidad FOREIGN KEY (Id_Unidad) REFERENCES Unidades(Id)
);

-- -------------------------------------------------------------
-- Clientes (NUEVA — quién solicita el servicio)
-- -------------------------------------------------------------
CREATE TABLE Clientes (
    Id         INT PRIMARY KEY AUTO_INCREMENT,
    Nombre     VARCHAR(255) NOT NULL,
    Contacto   VARCHAR(255),
    Direccion  VARCHAR(255),
    Id_Zona    INT,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT FK_Clientes_Zona FOREIGN KEY (Id_Zona) REFERENCES Zonas(Id)
);

-- -------------------------------------------------------------
-- Cronogramas (programación de servicios)
-- Ahora incluye: Id_Operador, Id_Cliente y Estado.
-- -------------------------------------------------------------
CREATE TABLE Cronogramas (
    Id           INT PRIMARY KEY AUTO_INCREMENT,
    Id_Salon     INT          NOT NULL,
    Id_Servicio  INT          NOT NULL,
    Id_Operador  INT          NOT NULL,
    Id_Cliente   INT,
    Fecha        DATE         NOT NULL,
    Horario      TIME         NOT NULL,
    Estado       VARCHAR(50)  NOT NULL DEFAULT 'Pendiente'
                 COMMENT 'Pendiente | En camino | Entregado | Cancelado',
    created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT FK_Cronogramas_Salon    FOREIGN KEY (Id_Salon)    REFERENCES Salones(Id),
    CONSTRAINT FK_Cronogramas_Servicio FOREIGN KEY (Id_Servicio) REFERENCES Servicios(Id),
    CONSTRAINT FK_Cronogramas_Operador FOREIGN KEY (Id_Operador) REFERENCES Operadores(Id),
    CONSTRAINT FK_Cronogramas_Cliente  FOREIGN KEY (Id_Cliente)  REFERENCES Clientes(Id)
);
