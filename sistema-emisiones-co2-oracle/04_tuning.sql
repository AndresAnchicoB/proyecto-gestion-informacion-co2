-- Propuestas de consultas ajustadas para Oracle 19c.
-- El rendimiento real depende del volumen de datos y debe confirmarse
-- con el plan de ejecucion (por ejemplo, DBMS_XPLAN.DISPLAY_CURSOR).

-- 1. ULTIMA MEDICION POR VEHICULO
-- CROSS APPLY busca la fila mas reciente para cada vehiculo y FETCH FIRST
-- limita cada busqueda a una sola fila. El indice compuesto
-- (id_vehiculo, fecha) puede ayudar a localizar y ordenar esas mediciones.
-- Se usa id_medicion como desempate para que el resultado sea determinista.
SELECT
    v.placa,
    m.fecha,
    m.co2_g_km
FROM vehiculo v
CROSS APPLY (
    SELECT
        m.fecha,
        m.co2_g_km
    FROM medicion_co2 m
    WHERE m.id_vehiculo = v.id_vehiculo
    ORDER BY m.fecha DESC, m.id_medicion DESC
    FETCH FIRST 1 ROW ONLY
) m
ORDER BY v.placa;


-- 2. PORCENTAJE DE VEHICULOS FUERA DE NORMA POR CIUDAD
-- El CTE obtiene una sola vez el conjunto de vehiculos infractores.
-- Asi se evita repetir la misma subconsulta EXISTS para el conteo y el
-- porcentaje. DISTINCT evita duplicados si hay varias mediciones infractoras.
WITH vehiculos_fuera_norma AS (
    SELECT DISTINCT
        v.id_vehiculo
    FROM vehiculo v
    INNER JOIN medicion_co2 m
        ON m.id_vehiculo = v.id_vehiculo
    INNER JOIN normativa n
        ON n.id_tipo = v.id_tipo
    WHERE m.co2_g_km > n.co2_max_permitido
      AND EXTRACT(YEAR FROM SYSDATE)
          BETWEEN n.anio_desde AND n.anio_hasta
)
SELECT
    c.nombre AS ciudad,
    COUNT(DISTINCT v.id_vehiculo) AS total_vehiculos,
    COUNT(DISTINCT fn.id_vehiculo) AS vehiculos_fuera_norma,
    ROUND(
        COUNT(DISTINCT fn.id_vehiculo) * 100
        / NULLIF(COUNT(DISTINCT v.id_vehiculo), 0),
        2
    ) AS porcentaje_fuera_norma
FROM ciudad c
LEFT JOIN vehiculo v
    ON v.id_ciudad = c.id_ciudad
LEFT JOIN vehiculos_fuera_norma fn
    ON fn.id_vehiculo = v.id_vehiculo
GROUP BY c.id_ciudad, c.nombre
ORDER BY porcentaje_fuera_norma DESC NULLS LAST;