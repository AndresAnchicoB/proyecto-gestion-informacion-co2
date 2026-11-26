-- Consultas de apoyo para explorar vehiculos, emisiones y mantenimientos.
-- Las primeras cinco son consultas generales; las siguientes cuatro
-- analizan tendencias, cambios y cumplimiento de la normativa.

-- 1. LISTAR TODOS LOS VEHICULOS
-- Muestra datos descriptivos del vehiculo junto con el nombre de su ciudad
-- y su tipo. Los INNER JOIN requieren que existan las relaciones asociadas.

SELECT
    V.PLACA,
    V.MODELO,
    C.NOMBRE AS CIUDAD,
    T.NOMBRE AS TIPO_VEHICULO
FROM VEHICULO V
INNER JOIN CIUDAD C
    ON V.ID_CIUDAD = C.ID_CIUDAD
INNER JOIN TIPO_VEHICULO T
    ON V.ID_TIPO = T.ID_TIPO;


-- 2. PROMEDIO DE CO2 POR CIUDAD
-- Relaciona cada medicion con el vehiculo y la ciudad donde esta registrado.
-- AVG calcula el promedio de las mediciones disponibles y ROUND lo deja
-- con dos decimales; GROUP BY produce una fila por ciudad.

SELECT
    C.NOMBRE AS CIUDAD,
    ROUND(AVG(M.CO2_G_KM), 2) AS PROMEDIO_CO2
FROM MEDICION_CO2 M
INNER JOIN VEHICULO V
    ON M.ID_VEHICULO = V.ID_VEHICULO
INNER JOIN CIUDAD C
    ON V.ID_CIUDAD = C.ID_CIUDAD
GROUP BY C.NOMBRE
ORDER BY C.NOMBRE;


-- 3. VEHICULOS QUE SUPERAN LA NORMATIVA VIGENTE
-- Compara cada medicion con el limite definido para el tipo de vehiculo.
-- Ademas de superar el limite, el año de la medicion debe estar dentro
-- del periodo de vigencia de esa normativa.

SELECT DISTINCT
    V.PLACA,
    T.NOMBRE AS TIPO_VEHICULO,
    M.CO2_G_KM,
    N.CO2_MAX_PERMITIDO
FROM VEHICULO V
INNER JOIN TIPO_VEHICULO T
    ON V.ID_TIPO = T.ID_TIPO
INNER JOIN MEDICION_CO2 M
    ON V.ID_VEHICULO = M.ID_VEHICULO
INNER JOIN NORMATIVA N
    ON T.ID_TIPO = N.ID_TIPO
WHERE M.CO2_G_KM > N.CO2_MAX_PERMITIDO
AND EXTRACT(YEAR FROM M.FECHA)
    BETWEEN N.ANIO_DESDE AND N.ANIO_HASTA;


-- 4. TOTAL DE MANTENIMIENTOS Y GASTO
-- POR VEHICULO, DE MAYOR A MENOR GASTO
-- LEFT JOIN conserva tambien vehiculos sin mantenimientos. COUNT cuenta
-- solo mantenimientos encontrados y NVL convierte en cero el gasto nulo.

SELECT
    V.PLACA,
    COUNT(M.ID_MANTENIMIENTO) AS TOTAL_MANTENIMIENTOS,
    NVL(SUM(M.COSTO), 0) AS GASTO_TOTAL
FROM VEHICULO V
LEFT JOIN MANTENIMIENTO M
    ON V.ID_VEHICULO = M.ID_VEHICULO
GROUP BY V.PLACA
ORDER BY GASTO_TOTAL DESC;


-- 5. ULTIMA MEDICION REGISTRADA POR VEHICULO
-- La subconsulta correlacionada busca la fecha maxima para cada vehiculo.
-- Si hay varias mediciones en esa misma fecha, se muestran todas.

SELECT
    V.PLACA,
    M.FECHA,
    M.CO2_G_KM
FROM VEHICULO V
INNER JOIN MEDICION_CO2 M
    ON V.ID_VEHICULO = M.ID_VEHICULO
WHERE M.FECHA = (
    SELECT MAX(M2.FECHA)
    FROM MEDICION_CO2 M2
    WHERE M2.ID_VEHICULO = V.ID_VEHICULO
);

-- =====================================================
-- CONSULTA 1:
-- RANKING DE LOS 5 VEHICULOS MAS CONTAMINANTES
-- ULTIMOS 3 MESES
-- =====================================================
-- Agrupa las mediciones recientes por vehiculo y calcula su promedio.
-- La consulta externa filtra los puestos 1 a 5; RANK conserva empates,
-- por lo que el resultado puede incluir mas de cinco vehiculos.

SELECT *
FROM (
    SELECT
        v.placa,
        tv.nombre AS tipo_vehiculo,
        ROUND(AVG(m.co2_g_km), 2) AS promedio_co2,
        -- Orden descendente asigna el puesto 1 al promedio mas alto.
        RANK() OVER (
            ORDER BY AVG(m.co2_g_km) DESC
        ) AS ranking
    FROM vehiculo v
    INNER JOIN tipo_vehiculo tv
        ON v.id_tipo = tv.id_tipo
    INNER JOIN medicion_co2 m
        ON v.id_vehiculo = m.id_vehiculo
    WHERE m.fecha >= ADD_MONTHS(SYSDATE, -3)
    GROUP BY v.placa, tv.nombre
)
WHERE ranking <= 5
ORDER BY ranking;


-- =====================================================
-- CONSULTA 2:
-- EVOLUCION MENSUAL POR VEHICULO
-- DIFERENCIA CON MES ANTERIOR Y PROMEDIO MOVIL
-- =====================================================
-- Los CTE (bloques WITH) separan la generacion de meses del calculo
-- de promedios, para que la consulta final pueda aplicar funciones analiticas.

WITH meses AS (
    -- Genera el mes actual y los once meses anteriores, desde el inicio
    -- de cada mes. LEVEL permite crear una fila por cada uno de los 12 meses.
    SELECT ADD_MONTHS(
        TRUNC(SYSDATE, 'MM'), 1 - LEVEL
    ) AS mes
    FROM dual
    CONNECT BY LEVEL <= 12
),
promedios AS (
    -- CROSS JOIN crea una combinacion por vehiculo y mes. El LEFT JOIN
    -- mantiene esas filas aunque no haya mediciones en algun mes.
    SELECT
        v.id_vehiculo,
        v.placa,
        me.mes,
        ROUND(AVG(m.co2_g_km), 2) AS promedio_co2
    FROM vehiculo v
    CROSS JOIN meses me
    LEFT JOIN medicion_co2 m
        ON m.id_vehiculo = v.id_vehiculo
        AND m.fecha >= me.mes
        AND m.fecha < ADD_MONTHS(me.mes, 1)
    GROUP BY
        v.id_vehiculo,
        v.placa,
        me.mes
)
SELECT
    placa,
    mes,
    -- AVG queda NULL cuando no existen mediciones para ese vehiculo y mes.
    promedio_co2,

    -- LAG obtiene el promedio de la fila del mes anterior del mismo vehiculo.
    -- Una diferencia positiva indica aumento; una negativa, disminucion.
    ROUND(
        promedio_co2 -
        LAG(promedio_co2) OVER (
            PARTITION BY id_vehiculo
            ORDER BY mes
        ), 2
    ) AS diferencia_mes_anterior,

    -- Promedia el mes actual y hasta los dos meses previos disponibles.
    ROUND(
        AVG(promedio_co2) OVER (
            PARTITION BY id_vehiculo
            ORDER BY mes
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS promedio_movil_3_meses

FROM promedios
ORDER BY placa, mes;


-- =====================================================
-- CONSULTA 3:
-- VEHICULOS CON MEJORA DESPUES DEL MANTENIMIENTO
-- REDUCCION SUPERIOR AL 10 POR CIENTO
-- =====================================================
-- Se compara, por cada mantenimiento, el promedio de emisiones en los
-- 30 dias previos y los 30 posteriores. La fecha del mantenimiento no se
-- incluye en ninguno de los dos periodos.

WITH comparacion AS (
    SELECT
        mt.id_mantenimiento,
        v.placa,
        mt.fecha AS fecha_mantenimiento,

        -- CASE aporta valores solo dentro del periodo previo; AVG ignora
        -- los NULL de las mediciones que no caen en ese intervalo.
        AVG(
            CASE
                WHEN m.fecha >= mt.fecha - 30
                 AND m.fecha < mt.fecha
                THEN m.co2_g_km
            END
        ) AS promedio_antes,

        -- El mismo criterio se aplica al periodo posterior al mantenimiento.
        AVG(
            CASE
                WHEN m.fecha > mt.fecha
                 AND m.fecha <= mt.fecha + 30
                THEN m.co2_g_km
            END
        ) AS promedio_despues

    FROM mantenimiento mt
    INNER JOIN vehiculo v
        ON mt.id_vehiculo = v.id_vehiculo
    LEFT JOIN medicion_co2 m
        ON m.id_vehiculo = mt.id_vehiculo
        AND m.fecha >= mt.fecha - 30
        AND m.fecha <= mt.fecha + 30

    GROUP BY
        mt.id_mantenimiento,
        v.placa,
        mt.fecha
)
SELECT
    id_mantenimiento,
    placa,
    fecha_mantenimiento,
    ROUND(promedio_antes, 2) AS promedio_antes,
    ROUND(promedio_despues, 2) AS promedio_despues,

    -- Calcula la reduccion porcentual respecto del promedio previo.
    ROUND(
        (promedio_antes - promedio_despues)
        / promedio_antes * 100, 2
    ) AS porcentaje_mejora

FROM comparacion
-- Se excluyen comparaciones sin un promedio previo positivo o sin datos
-- posteriores, y se conservan solo reducciones mayores al 10 por ciento.
WHERE promedio_antes > 0
  AND promedio_despues IS NOT NULL
  AND (promedio_antes - promedio_despues)
      / promedio_antes * 100 > 10

ORDER BY porcentaje_mejora DESC;


-- =====================================================
-- CONSULTA 4:
-- PORCENTAJE DE VEHICULOS FUERA DE NORMA POR CIUDAD
-- =====================================================
-- Para cada ciudad cuenta los vehiculos registrados y aquellos que tienen
-- al menos una medicion por encima del limite de una normativa vigente
-- en el año actual. EXISTS evita duplicar vehiculos por multiples mediciones.

SELECT
    c.nombre AS ciudad,

    -- DISTINCT asegura que cada vehiculo se cuente una sola vez.
    COUNT(DISTINCT v.id_vehiculo) AS total_vehiculos,

    -- CASE entrega el identificador solo si EXISTS encuentra una medicion
    -- infractora; COUNT ignora los NULL de los vehiculos que cumplen.
    COUNT(DISTINCT CASE
        WHEN EXISTS (
            SELECT 1
            FROM medicion_co2 m
            INNER JOIN normativa n
                ON n.id_tipo = v.id_tipo
            WHERE m.id_vehiculo = v.id_vehiculo
              AND m.co2_g_km > n.co2_max_permitido
              AND EXTRACT(YEAR FROM SYSDATE)
                  BETWEEN n.anio_desde AND n.anio_hasta
        )
        THEN v.id_vehiculo
    END) AS vehiculos_fuera_norma,

    -- Divide los vehiculos infractores por el total de la ciudad y expresa
    -- el resultado como porcentaje. NULLIF protege el divisor si es cero.
    ROUND(
        COUNT(DISTINCT CASE
            WHEN EXISTS (
                SELECT 1
                FROM medicion_co2 m
                INNER JOIN normativa n
                    ON n.id_tipo = v.id_tipo
                WHERE m.id_vehiculo = v.id_vehiculo
                  AND m.co2_g_km > n.co2_max_permitido
                  AND EXTRACT(YEAR FROM SYSDATE)
                      BETWEEN n.anio_desde AND n.anio_hasta
            )
            THEN v.id_vehiculo
        END) * 100
        / NULLIF(COUNT(DISTINCT v.id_vehiculo), 0),
        2
    ) AS porcentaje_fuera_norma

FROM ciudad c
-- LEFT JOIN incluye ciudades que aun no tienen vehiculos registrados.
LEFT JOIN vehiculo v
    ON c.id_ciudad = v.id_ciudad

GROUP BY c.id_ciudad, c.nombre
-- Las ciudades sin vehiculos quedan al final porque su porcentaje es NULL.
ORDER BY porcentaje_fuera_norma DESC NULLS LAST;


-- =====================================================
-- FIN DE LAS 4 CONSULTAS AVANZADAS
-- =====================================================