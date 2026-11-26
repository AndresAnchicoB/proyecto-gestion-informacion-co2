-- Ejecutar DESPUÉS de 01_modelo_fisico.sql (las secuencias empiezan en 1,
-- por eso los ids de abajo se asumen del 1 en adelante).
-- =====================================================================

-- Este script carga datos de ejemplo para probar el modelo y las consultas.
-- Inserta primero los catalogos y las entidades relacionadas, y despues
-- genera mediciones, prueba MERGE y clasifica las mediciones por nivel.

-- Tablas de clasificación para el INSERT ALL (misma estructura que MEDICION_CO2)
-- CREATE TABLE AS copia las columnas y tipos; WHERE 1 = 0 deja las tablas vacias.
CREATE TABLE medicion_baja  AS SELECT * FROM medicion_co2 WHERE 1 = 0;
CREATE TABLE medicion_media AS SELECT * FROM medicion_co2 WHERE 1 = 0;
CREATE TABLE medicion_alta  AS SELECT * FROM medicion_co2 WHERE 1 = 0;

-- CIUDAD (5)   ids: 1 Cali, 2 Bogotá, 3 Medellín, 4 Barranquilla, 5 Bucaramanga
-- Catalogo geografico que luego se referencia desde VEHICULO.
INSERT INTO ciudad (nombre, departamento, poblacion) VALUES ('Cali',         'Valle del Cauca', 2280000);
INSERT INTO ciudad (nombre, departamento, poblacion) VALUES ('Bogotá',       'Cundinamarca',    7900000);
INSERT INTO ciudad (nombre, departamento, poblacion) VALUES ('Medellín',     'Antioquia',       2570000);
INSERT INTO ciudad (nombre, departamento, poblacion) VALUES ('Barranquilla', 'Atlántico',       1300000);
INSERT INTO ciudad (nombre, departamento, poblacion) VALUES ('Bucaramanga',  'Santander',        610000);


-- TIPO_VEHICULO (4)   ids: 1 Automóvil, 2 Camioneta, 3 Bus, 4 Motocicleta
-- El factor de emision base sirve como referencia por categoria.
INSERT INTO tipo_vehiculo (nombre, descripcion, factor_emision_base) VALUES ('Automóvil',   'Vehículo particular de pasajeros', 0.1500);
INSERT INTO tipo_vehiculo (nombre, descripcion, factor_emision_base) VALUES ('Camioneta',   'Camioneta o SUV de uso mixto',     0.2000);
INSERT INTO tipo_vehiculo (nombre, descripcion, factor_emision_base) VALUES ('Bus',         'Transporte público de pasajeros',  0.8000);
INSERT INTO tipo_vehiculo (nombre, descripcion, factor_emision_base) VALUES ('Motocicleta', 'Vehículo de dos ruedas',           0.0900);

-- COMBUSTIBLE (5)   ids: 1 Gasolina, 2 Diésel, 3 Gas natural, 4 GLP, 5 Híbrido
-- El factor teorico distingue el CO2 asociado a cada combustible.
INSERT INTO combustible (nombre, factor_co2_teorico) VALUES ('Gasolina',     2.3100);
INSERT INTO combustible (nombre, factor_co2_teorico) VALUES ('Diésel',       2.6800);
INSERT INTO combustible (nombre, factor_co2_teorico) VALUES ('Gas natural',  1.9800);
INSERT INTO combustible (nombre, factor_co2_teorico) VALUES ('GLP',          1.5100);
INSERT INTO combustible (nombre, factor_co2_teorico) VALUES ('Híbrido',      1.1500);


-- PROPIETARIO (5)   ids: 1 a 5
-- Incluye personas naturales y juridicas para poblar ambos tipos de propietario.
INSERT INTO propietario (nombre, tipo_persona, email) VALUES ('Carlos Ramírez',            'NATURAL',  'carlos.ramirez@correo.com');
INSERT INTO propietario (nombre, tipo_persona, email) VALUES ('Laura Gómez',               'NATURAL',  'laura.gomez@correo.com');
INSERT INTO propietario (nombre, tipo_persona, email) VALUES ('Andrés Pérez',              'NATURAL',  'andres.perez@correo.com');
INSERT INTO propietario (nombre, tipo_persona, email) VALUES ('Transportes Metro S.A.S.',  'JURIDICA', 'contacto@transmetro.com');
INSERT INTO propietario (nombre, tipo_persona, email) VALUES ('Mensajería Express Ltda.',  'JURIDICA', 'info@mensajeriaexpress.com');

-- VEHICULO (10)   ids: 1 a 10 (orden de inserción)
-- Columnas FK: ciudad, tipo, combustible, propietario
-- Los cuatro identificadores relacionan cada vehiculo con los catalogos
-- y propietarios insertados arriba.
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('CLI101', 'Chevrolet Spark',   2012, 1000, 1, 1, 1, 1);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('CLI202', 'Renault Logan',     2018, 1600, 1, 1, 1, 2);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BOG303', 'Toyota Hilux',      2010, 2400, 2, 2, 2, 3);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BOG404', 'Mazda CX-5',        2020, 2000, 2, 2, 1, 1);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('MED505', 'Hino Serie 500',    2008, 5100, 3, 3, 2, 4);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('MED606', 'Yutong Urbano',     2019, 6700, 3, 3, 3, 4);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BAQ707', 'Yamaha FZ',         2016,  150, 4, 4, 1, 5);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BAQ808', 'Honda CB',          2012,  125, 4, 4, 1, 2);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BGA909', 'Kia Picanto',       2022, 1250, 5, 1, 5, 3);
INSERT INTO vehiculo (placa, modelo, anio_fabricacion, cilindraje, id_ciudad, id_tipo, id_combustible, id_propietario)
VALUES ('BGA010', 'Chevrolet Aveo',    2009, 1600, 5, 1, 4, 5);

-- NORMATIVA (2 rangos de años de fabricación por tipo = 8 filas)
-- Un vehículo se rige por la normativa cuyo rango incluye su año de fabricación.
-- Los rangos no se solapan para un mismo tipo; el limite varia por categoria
-- y por año de fabricacion.
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (1, 2000, 2014, 190);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (1, 2015, 2099, 150);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (2, 2000, 2014, 230);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (2, 2015, 2099, 190);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (3, 2000, 2014, 900);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (3, 2015, 2099, 750);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (4, 2000, 2014, 120);
INSERT INTO normativa (id_tipo, anio_desde, anio_hasta, co2_max_permitido) VALUES (4, 2015, 2099,  90);

-- MANTENIMIENTO (15). Las fechas son relativas a hoy (SYSDATE) para que las
-- consultas de "último año" y "±30 días" siempre tengan datos.
-- Cada fila queda asociada al vehiculo por id_vehiculo; costos y observaciones
-- permiten probar los resumenes de gasto y la comparacion de emisiones.
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (1,  TRUNC(SYSDATE) - 100, 'Cambio de aceite',           180000, 'Lubricentro Cali',        'Aceite y filtro');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (1,  TRUNC(SYSDATE) - 250, 'Revisión técnico-mecánica',  220000, 'CDA Cali Centro',         'Aprobada sin novedades');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (2,  TRUNC(SYSDATE) -  60, 'Cambio de filtros',          150000, 'Taller Sur Cali',         'Filtro de aire y combustible');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (3,  TRUNC(SYSDATE) - 150, 'Cambio de catalizador',     1850000, 'Diesel Service Bogotá',   'Catalizador por exceso de emisiones');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (3,  TRUNC(SYSDATE) - 280, 'Cambio de aceite',           260000, 'Diesel Service Bogotá',   'Aceite para motor diésel');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (4,  TRUNC(SYSDATE) - 180, 'Revisión técnico-mecánica',  240000, 'CDA Bogotá Norte',        'Aprobada');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (5,  TRUNC(SYSDATE) - 200, 'Ajuste de motor',           3200000, 'Taller Pesados Medellín', 'Calibración de inyectores');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (5,  TRUNC(SYSDATE) - 310, 'Cambio de filtros',          540000, 'Taller Pesados Medellín', 'Filtros de aire y combustible');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (6,  TRUNC(SYSDATE) -  90, 'Cambio de aceite',           620000, 'Taller Pesados Medellín', 'Aceite y filtro de motor a gas');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (7,  TRUNC(SYSDATE) - 120, 'Ajuste de motor',            280000, 'Moto Taller Barranquilla','Sincronización y carburación');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (7,  TRUNC(SYSDATE) -  40, 'Cambio de aceite',            90000, 'Moto Taller Barranquilla','Aceite sintético');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (8,  TRUNC(SYSDATE) -  75, 'Cambio de filtros',           70000, 'Moto Taller Barranquilla','Filtro de aire');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (9,  TRUNC(SYSDATE) - 130, 'Revisión técnico-mecánica',  200000, 'CDA Bucaramanga',         'Aprobada');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (10, TRUNC(SYSDATE) -  95, 'Cambio de catalizador',     1200000, 'Taller Santander Motors', 'Catalizador agotado');
INSERT INTO mantenimiento (id_vehiculo, fecha, tipo_mantenimiento, costo, taller, observaciones)
VALUES (10, TRUNC(SYSDATE) - 220, 'Cambio de aceite',           170000, 'Taller Santander Motors', 'Aceite y filtro');

-- MEDICION_CO2: 20 mediciones por vehículo = 200 filas, una cada 18 días
-- hacia atrás desde ayer (cubre casi un año).
--   * base_co2 = nivel típico de cada vehículo (g/km).
--   * Variación de -5% a +5% calculada con MOD (datos reproducibles).
--   * Si el vehículo ya tuvo un 'Ajuste de motor' o 'Cambio de catalizador'
--     antes de la medición, las emisiones bajan 15% (se ve la mejora
--     post-mantenimiento en las consultas analíticas).
--   * Los vehículos 3, 5, 7 y 10 superan su normativa antes del mantenimiento.
-- CONNECT BY genera 20 numeros; el CROSS JOIN combina cada numero con cada
-- vehiculo para producir una medicion por vehiculo y periodo.
INSERT INTO medicion_co2 (id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
SELECT v.id_vehiculo,
       -- Las fechas retroceden 18 dias por fila, comenzando ayer.
       TRUNC(SYSDATE) - 1 - (g.n - 1) * 18,
       -- El CO2 parte de base_co2, recibe una variacion reproducible
       -- de -5% a +5% y baja al 85% tras un mantenimiento correctivo previo.
       ROUND(v.base_co2
             * (1 + (MOD(v.id_vehiculo * 7 + g.n * 13, 11) - 5) / 100)
             * CASE WHEN EXISTS (SELECT 1
                                 FROM mantenimiento m
                                 WHERE m.id_vehiculo = v.id_vehiculo
                                   AND m.tipo_mantenimiento IN ('Ajuste de motor', 'Cambio de catalizador')
                                 AND m.fecha <= TRUNC(SYSDATE) - 1 - (g.n - 1) * 18)
                    THEN 0.85 ELSE 1 END, 2),
       -- Temperatura, humedad y kilometraje se generan con valores
       -- deterministas para tener datos de prueba variados y repetibles.
       18 + MOD(v.id_vehiculo + g.n * 3, 12),
       55 + MOD(v.id_vehiculo + g.n * 5, 30),
       15000 + v.id_vehiculo * 8000 + (20 - g.n) * 900
FROM (SELECT id_vehiculo,
             -- Define el nivel base de CO2 de cada vehiculo para la serie.
             CASE id_vehiculo
                 WHEN 1  THEN 175
                 WHEN 2  THEN 140
                 WHEN 3  THEN 245
                 WHEN 4  THEN 175
                 WHEN 5  THEN 930
                 WHEN 6  THEN 700
                 WHEN 7  THEN 100
                 WHEN 8  THEN 105
                 WHEN 9  THEN 95
                 WHEN 10 THEN 205
                 ELSE 150
             END AS base_co2
      FROM vehiculo) v
-- LEVEL crea los 20 periodos que se combinan con cada vehiculo.
CROSS JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 20) g;

-- MERGE: actualiza o inserta la medición DEL DÍA de un vehículo dado.
--   Si ya existe una medición de ese vehículo en el día -> UPDATE.
--   Si no existe -> INSERT.
-- La condicion por intervalo incluye cualquier hora del dia. Esta primera
-- carga inserta la medicion de ejemplo si aun no existe.
MERGE INTO medicion_co2 m
-- DUAL permite definir una unica fila de origen para la operacion MERGE.
USING (SELECT 3 AS id_vehiculo,
              TRUNC(SYSDATE) AS fecha,
              242.30 AS co2_g_km,
              24.50  AS temperatura,
              68.00  AS humedad,
              56500  AS kilometraje
       FROM dual) s
-- MATCHED compara vehiculo y dia; si coincide, reemplaza los valores
-- de la medicion existente, sin crear una fila duplicada para ese dia.
ON (m.id_vehiculo = s.id_vehiculo AND m.fecha >= s.fecha AND m.fecha < s.fecha + 1)
WHEN MATCHED THEN
    UPDATE SET m.co2_g_km    = s.co2_g_km,
               m.temperatura = s.temperatura,
               m.humedad     = s.humedad,
               m.kilometraje = s.kilometraje
WHEN NOT MATCHED THEN
    INSERT (id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
    VALUES (s.id_vehiculo, s.fecha, s.co2_g_km, s.temperatura, s.humedad, s.kilometraje);

-- Segunda ejecución (mismo vehículo y día, nuevo valor): hace UPDATE.
-- Al ejecutarse despues del primer MERGE, encuentra la fila de hoy y
-- actualiza sus datos con los nuevos valores de origen.
MERGE INTO medicion_co2 m
USING (SELECT 3 AS id_vehiculo,
              TRUNC(SYSDATE) AS fecha,
              239.10 AS co2_g_km,
              25.00  AS temperatura,
              66.00  AS humedad,
              56520  AS kilometraje
       FROM dual) s
ON (m.id_vehiculo = s.id_vehiculo AND m.fecha >= s.fecha AND m.fecha < s.fecha + 1)
WHEN MATCHED THEN
    UPDATE SET m.co2_g_km    = s.co2_g_km,
               m.temperatura = s.temperatura,
               m.humedad     = s.humedad,
               m.kilometraje = s.kilometraje
WHEN NOT MATCHED THEN
    INSERT (id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
    VALUES (s.id_vehiculo, s.fecha, s.co2_g_km, s.temperatura, s.humedad, s.kilometraje);

-- INSERT ALL multicondicional: clasifica cada medición en una de 3 tablas
--   baja  : co2 < 100
--   media : co2 entre 100 y 200
--   alta  : co2 > 200
-- Lee cada fila de MEDICION_CO2 una sola vez y la inserta en la tabla
-- correspondiente segun CO2_G_KM, de acuerdo con los rangos indicados.
INSERT ALL
    WHEN co2_g_km < 100 THEN
        INTO medicion_baja  (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
        VALUES (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
    WHEN co2_g_km BETWEEN 100 AND 200 THEN
        INTO medicion_media (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
        VALUES (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
    WHEN co2_g_km > 200 THEN
        INTO medicion_alta  (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
        VALUES (id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje)
SELECT id_medicion, id_vehiculo, fecha, co2_g_km, temperatura, humedad, kilometraje
FROM medicion_co2;

-- Confirma como una unidad los INSERT, MERGE y clasificaciones anteriores.
COMMIT;

-- Verificación rápida: cantidad de filas por tabla
-- (mínimos pedidos: 5 / 4 / 5 / 3 / 10 / 100 / 15 / normativas por tipo)
-- UNION ALL apila los conteos de las tablas en un unico resultado para
-- revisar rapidamente que la carga haya generado las filas esperadas.
SELECT 'CIUDAD' AS tabla, COUNT(*) AS filas FROM ciudad
UNION ALL SELECT 'TIPO_VEHICULO',  COUNT(*) FROM tipo_vehiculo
UNION ALL SELECT 'COMBUSTIBLE',    COUNT(*) FROM combustible
UNION ALL SELECT 'PROPIETARIO',    COUNT(*) FROM propietario
UNION ALL SELECT 'VEHICULO',       COUNT(*) FROM vehiculo
UNION ALL SELECT 'NORMATIVA',      COUNT(*) FROM normativa
UNION ALL SELECT 'MANTENIMIENTO',  COUNT(*) FROM mantenimiento
UNION ALL SELECT 'MEDICION_CO2',   COUNT(*) FROM medicion_co2
UNION ALL SELECT 'MEDICION_BAJA',  COUNT(*) FROM medicion_baja
UNION ALL SELECT 'MEDICION_MEDIA', COUNT(*) FROM medicion_media
UNION ALL SELECT 'MEDICION_ALTA',  COUNT(*) FROM medicion_alta;