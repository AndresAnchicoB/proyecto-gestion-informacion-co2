-- Sistema de Monitoreo de Emisiones CO2 - Oracle 19c o superior
-- Define la estructura de almacenamiento: tablas, claves, restricciones,
-- particiones e indices para el sistema de monitoreo.

-- SECUENCIAS
-- Cada secuencia genera identificadores numericos consecutivos. Los DEFAULT
-- de las tablas las consumen cuando se inserta una fila sin indicar su ID.
CREATE SEQUENCE seq_ciudad        START WITH 1;
CREATE SEQUENCE seq_tipo          START WITH 1;
CREATE SEQUENCE seq_combustible   START WITH 1;
CREATE SEQUENCE seq_propietario   START WITH 1;
CREATE SEQUENCE seq_vehiculo      START WITH 1;
CREATE SEQUENCE seq_medicion      START WITH 1;
CREATE SEQUENCE seq_mantenimiento START WITH 1;
CREATE SEQUENCE seq_normativa     START WITH 1;

-- TABLAS
-- Las claves primarias identifican cada registro; las claves foraneas
-- mantienen las relaciones entre entidades y los CHECK validan rangos/valores.
CREATE TABLE ciudad (
    id_ciudad     NUMBER DEFAULT seq_ciudad.NEXTVAL PRIMARY KEY,
    nombre        VARCHAR2(100) NOT NULL,
    departamento  VARCHAR2(50),
    poblacion     NUMBER CHECK (poblacion >= 0)
);

-- Catalogo de categorias de vehiculo y su factor de emision de referencia.
CREATE TABLE tipo_vehiculo (
    id_tipo              NUMBER DEFAULT seq_tipo.NEXTVAL PRIMARY KEY,
    nombre               VARCHAR2(50) NOT NULL UNIQUE,
    descripcion          VARCHAR2(200),
    factor_emision_base  NUMBER(6,4) CHECK (factor_emision_base > 0)
);

-- Catalogo de combustibles y su factor teorico de CO2.
CREATE TABLE combustible (
    id_combustible      NUMBER DEFAULT seq_combustible.NEXTVAL PRIMARY KEY,
    nombre              VARCHAR2(30) NOT NULL UNIQUE,
    factor_co2_teorico  NUMBER(8,4)
);

-- Datos de contacto y clasificacion de personas propietarias.
CREATE TABLE propietario (
    id_propietario  NUMBER DEFAULT seq_propietario.NEXTVAL PRIMARY KEY,
    nombre          VARCHAR2(150) NOT NULL,
    tipo_persona    VARCHAR2(10) CHECK (tipo_persona IN ('NATURAL', 'JURIDICA')),
    email           VARCHAR2(100) UNIQUE
);

-- Registro principal del parque automotor. Sus claves foraneas enlazan
-- cada vehiculo con ciudad, categoria, combustible y propietario.
CREATE TABLE vehiculo (
    id_vehiculo       NUMBER DEFAULT seq_vehiculo.NEXTVAL PRIMARY KEY,
    placa             VARCHAR2(10) NOT NULL UNIQUE,
    modelo            VARCHAR2(50),
    -- Oracle no permite SYSDATE dentro de un CHECK (error ORA-02436),
    -- por eso se usa un tope fijo de 2100 en lugar del año actual.
    anio_fabricacion  NUMBER CHECK (anio_fabricacion BETWEEN 1900 AND 2100),
    cilindraje        NUMBER,
    id_ciudad         NUMBER NOT NULL REFERENCES ciudad (id_ciudad),
    id_tipo           NUMBER NOT NULL REFERENCES tipo_vehiculo (id_tipo),
    id_combustible    NUMBER NOT NULL REFERENCES combustible (id_combustible),
    id_propietario    NUMBER NOT NULL REFERENCES propietario (id_propietario)
);

-- Historial de emisiones y condiciones asociadas a cada medicion.
-- La particion por rango usa FECHA; INTERVAL crea particiones mensuales
-- automaticamente para fechas posteriores al limite de la particion inicial.
CREATE TABLE medicion_co2 (
    id_medicion  NUMBER DEFAULT seq_medicion.NEXTVAL PRIMARY KEY,
    id_vehiculo  NUMBER NOT NULL REFERENCES vehiculo (id_vehiculo),
    fecha        DATE NOT NULL,
    co2_g_km     NUMBER(8,2) CHECK (co2_g_km BETWEEN 0 AND 1000),
    temperatura  NUMBER(5,2),
    humedad      NUMBER(5,2) CHECK (humedad BETWEEN 0 AND 100),
    kilometraje  NUMBER
)
PARTITION BY RANGE (fecha)
INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
(
    -- Particion inicial para fechas anteriores al 1 de enero de 2025.
    PARTITION p_inicial VALUES LESS THAN (DATE '2025-01-01')
);

-- Historial de trabajos realizados a cada vehiculo y sus costos.
CREATE TABLE mantenimiento (
    id_mantenimiento    NUMBER DEFAULT seq_mantenimiento.NEXTVAL PRIMARY KEY,
    id_vehiculo         NUMBER NOT NULL REFERENCES vehiculo (id_vehiculo),
    fecha               DATE NOT NULL,
    tipo_mantenimiento  VARCHAR2(50),
    costo               NUMBER,
    taller              VARCHAR2(100),
    observaciones       VARCHAR2(500)
);

-- Limites permitidos por categoria de vehiculo y rango de años de fabricacion.
CREATE TABLE normativa (
    id_normativa       NUMBER DEFAULT seq_normativa.NEXTVAL PRIMARY KEY,
    id_tipo            NUMBER NOT NULL REFERENCES tipo_vehiculo (id_tipo),
    anio_desde         NUMBER,
    anio_hasta         NUMBER,
    co2_max_permitido  NUMBER CHECK (co2_max_permitido > 0),
    CHECK (anio_desde <= anio_hasta)
);

-- ÍNDICES
-- Aceleran busquedas y joins frecuentes en reportes. Los indices LOCAL
-- siguen el particionamiento de MEDICION_CO2 y se administran por particion.
-- Reportes y promedios por ciudad
CREATE INDEX idx_vehiculo_ciudad ON vehiculo (id_ciudad);
-- Join con normativa y reportes por tipo de vehículo
CREATE INDEX idx_vehiculo_tipo ON vehiculo (id_tipo);
-- Join vehículo -> mediciones
CREATE INDEX idx_medicion_vehiculo ON medicion_co2 (id_vehiculo) LOCAL;
-- Filtros por rango de fechas (últimos 3 meses, último año)
CREATE INDEX idx_medicion_fecha ON medicion_co2 (fecha) LOCAL;
-- Última medición por vehículo y evolución mensual (LAG)
CREATE INDEX idx_medicion_vehiculo_fecha ON medicion_co2 (id_vehiculo, fecha) LOCAL;
-- Mediciones 30 días antes/después de cada mantenimiento
CREATE INDEX idx_mantenimiento_vehiculo_fecha ON mantenimiento (id_vehiculo, fecha);

-- COMENTARIOS DEL DICCIONARIO
-- COMMENT ON guarda descripciones en los metadatos de Oracle para facilitar
-- la exploracion del esquema desde herramientas de administracion.
COMMENT ON TABLE ciudad        IS 'Ciudades donde se registran vehículos';
COMMENT ON TABLE tipo_vehiculo IS 'Tipos de vehículo';
COMMENT ON TABLE combustible   IS 'Tipos de combustible';
COMMENT ON TABLE propietario   IS 'Propietarios de vehículos';
COMMENT ON TABLE vehiculo      IS 'Parque automotor registrado';
COMMENT ON TABLE medicion_co2  IS 'Mediciones diarias de CO2, particionada por mes';
COMMENT ON TABLE mantenimiento IS 'Mantenimientos de los vehículos';
COMMENT ON TABLE normativa     IS 'Límites de CO2 por tipo de vehículo y rango de años';

COMMENT ON COLUMN vehiculo.placa              IS 'Placa única del vehículo';
COMMENT ON COLUMN medicion_co2.fecha          IS 'Fecha de medición (clave de partición)';
COMMENT ON COLUMN medicion_co2.co2_g_km       IS 'CO2 en gramos por kilómetro (0 a 1000)';
COMMENT ON COLUMN normativa.co2_max_permitido IS 'Límite máximo de CO2 permitido (g/km)';