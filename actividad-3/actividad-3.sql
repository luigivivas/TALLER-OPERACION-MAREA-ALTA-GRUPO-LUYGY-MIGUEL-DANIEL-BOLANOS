-- =============================================================================
-- ACTIVIDAD 3 · EL TERRITORIO EN DATOS
-- Bases de Datos · MySQL 8.x · Base de datos de práctica: geografia
-- -----------------------------------------------------------------------------
-- Grupo 04
--   Integrantes : Micolta Garces Jorge Ivan
--                 Vivas Moreno Luygy Ruben
--                 Estupiñan Valenzuela Erika Alexandra
-- Entrega de  : Luygy Ruben Vivas Moreno
-- Guía        : https://github.com/ProfeLucio/BD-2026-2/tree/main/actividad-3
-- -----------------------------------------------------------------------------
-- ORDEN DE TRABAJO (el mismo de la guía):
--   Paso 0  Carga original + copia sin cambios
--   CHECK-IN (viernes 27/11)  ->  Pregunta 1, Pregunta 2 y Paso común C1
--   Preguntas 3 y 4           ->  sobre la carga original (copia sin cambios)
--   Pasos comunes C2 a C9
--   Preguntas 5 y 6           ->  análisis después de la preparación común
--   Preguntas 7, 8 y 9        ->  mantenimiento (la 9 en una copia desechable)
--
-- CONVENCIONES
--   * Cada bloque lleva un comentario con el paso o la pregunta que resuelve.
--   * Las comprobaciones "antes / después" van marcadas con  -- [ANTES]  y
--     -- [DESPUÉS]  para poder capturarlas como evidencia.
--   * NULL significa "dato desconocido"; nunca se reemplaza por 0.
--   * Los datos de práctica son ficticios.
--
-- CÓMO EJECUTARLO
--   Cliente mysql, parado en la carpeta actividad-3 :
--       mysql -u root --default-character-set=utf8mb4 --table
--       mysql> SOURCE data_geografia.sql;      (Paso 0)
--       mysql> SOURCE actividad-3.sql;         (o copiar bloque por bloque)
--   HeidiSQL / Workbench: cargar data_geografia.sql y ejecutarlo; luego abrir
--   este archivo y ejecutar bloque por bloque para capturar cada evidencia.
-- =============================================================================


-- =============================================================================
-- PASO 0 · CARGA ORIGINAL Y COPIA SIN CAMBIOS
-- =============================================================================

-- Paso 0.1 · Carga original.
-- Ejecutar ANTES de este archivo:  SOURCE data_geografia.sql;
-- (elimina y vuelve a crear la base geografia con los datos originales)
USE geografia;

-- Paso 0.2 · Verificar versión y volumen de la carga original.
SELECT VERSION() AS version_mysql, DATABASE() AS base_en_uso;

SELECT (SELECT COUNT(*) FROM continente)   AS continentes,
       (SELECT COUNT(*) FROM pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM ciudad)       AS ciudades;

-- Paso 0.3 · Copia local SIN CAMBIOS de la carga original.
-- La guía pide que las preguntas 3 y 4 se evalúen sobre la carga original y no
-- sobre la base ya modificada por C1. En lugar de recargar el script, se deja
-- una copia de solo lectura (geografia_original) hecha ANTES de aplicar C1.
DROP DATABASE IF EXISTS geografia_original;
CREATE DATABASE geografia_original CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_original.continente   LIKE geografia.continente;
CREATE TABLE geografia_original.pais         LIKE geografia.pais;
CREATE TABLE geografia_original.departamento LIKE geografia.departamento;
CREATE TABLE geografia_original.ciudad       LIKE geografia.ciudad;

INSERT INTO geografia_original.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_original.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_original.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_original.ciudad       SELECT * FROM geografia.ciudad;

-- Comprobación: la copia tiene exactamente los mismos registros que la carga.
SELECT (SELECT COUNT(*) FROM geografia_original.continente)   AS continentes,
       (SELECT COUNT(*) FROM geografia_original.pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM geografia_original.departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM geografia_original.ciudad)       AS ciudades;


-- =============================================================================
-- CHECK-IN EN CLASE · CONSULTAS 1 Y 2 + PASO C1
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Pregunta 1
-- Encuentre los países y territorios que contienen la palabra «Isla» en su
-- nombre.
-- Criterio: se busca la PALABRA completa «Isla». Se rodea el nombre con
-- espacios para que el patrón ' Isla ' solo coincida con palabras completas y
-- no con «Islas ...» (plural) ni con «Islandia» (contiene la cadena «Isla»).
-- -----------------------------------------------------------------------------
USE geografia;

SELECT nombre AS pais_o_territorio,
       codigo_iso2,
       codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;

-- Pregunta 1 (comprobación) · Qué coincidencias de la subcadena «Isla» se
-- descartaron y por qué. Muestra las 21 coincidencias del patrón '%Isla%'.
SELECT nombre AS pais_o_territorio,
       CASE
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Isla %'  THEN 'Palabra Isla (cumple)'
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Islas %' THEN 'Plural Islas (descartada)'
         ELSE 'Parte de otra palabra (descartada)'
       END AS clasificacion
FROM pais
WHERE nombre LIKE '%Isla%'
ORDER BY clasificacion, nombre;

-- -----------------------------------------------------------------------------
-- Pregunta 2
-- Construya la ficha geográfica de Buenaventura: ciudad, código DIVIPOLA,
-- departamento, país y continente.
-- Se recorre la jerarquía completa: ciudad -> departamento -> país -> continente.
-- -----------------------------------------------------------------------------
SELECT c.nombre          AS ciudad,
       c.codigo_divipola AS codigo_divipola,
       d.nombre          AS departamento,
       p.nombre          AS pais,
       co.nombre         AS continente
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
JOIN continente co  ON co.id_continente  = p.id_continente
WHERE c.nombre = 'Buenaventura';

-- -----------------------------------------------------------------------------
-- Paso común C1
-- Agregar a la tabla de ciudades la población estimada en habitantes: entero
-- mayor o igual a cero y que admita NULL cuando se desconozca.
-- -----------------------------------------------------------------------------
-- [ANTES] Estructura de la tabla ciudad
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT UNSIGNED NULL
      COMMENT 'Población estimada en habitantes; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada >= 0);

-- [DESPUÉS] El atributo quedó agregado, admite NULL y tiene su restricción
DESCRIBE ciudad;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'chk_ciudad_poblacion';

-- Las ciudades existentes quedan sin valor (desconocido), no en cero.
SELECT COUNT(*) AS ciudades, COUNT(poblacion_estimada) AS con_poblacion_conocida
FROM ciudad;


-- =============================================================================
-- PREGUNTAS 3 Y 4 · SOBRE LA CARGA ORIGINAL (copia geografia_original)
-- =============================================================================
USE geografia_original;

-- -----------------------------------------------------------------------------
-- Pregunta 3
-- Identifique las divisiones administrativas de Colombia que no tienen
-- ciudades registradas.
-- LEFT JOIN conserva todas las divisiones; las que no encuentran ciudad
-- quedan con c.id_ciudad NULL, y ese NULL es lo que se filtra.
-- -----------------------------------------------------------------------------
SELECT d.id_departamento,
       d.codigo_iso3166_2,
       d.nombre AS division_administrativa,
       d.tipo
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
  AND c.id_ciudad IS NULL
ORDER BY d.nombre;

-- Pregunta 3 (comprobación) · Respalda el resultado: si la consulta no devuelve
-- filas debe ser porque ninguna división colombiana está sin ciudades.
SELECT COUNT(*)  AS divisiones_colombia,
       SUM(x.n = 0) AS divisiones_sin_ciudades,
       MIN(x.n)  AS minimo_de_ciudades_por_division,
       MAX(x.n)  AS maximo_de_ciudades_por_division
FROM (SELECT d.id_departamento, COUNT(c.id_ciudad) AS n
      FROM departamento d
      JOIN pais p ON p.id_pais = d.id_pais
      LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
      WHERE p.codigo_iso2 = 'CO'
      GROUP BY d.id_departamento) x;

-- -----------------------------------------------------------------------------
-- Pregunta 4
-- Presente por continente la cantidad de países y territorios, divisiones
-- administrativas y ciudades registradas, evitando contabilizar varias veces
-- un mismo país, división administrativa o ciudad.
-- Al encadenar JOIN, cada país se repite por cada división y cada división por
-- cada ciudad; por eso se cuenta con COUNT(DISTINCT id). LEFT JOIN conserva los
-- continentes y países que no tienen niveles inferiores.
-- -----------------------------------------------------------------------------
SELECT co.nombre                        AS continente,
       COUNT(DISTINCT p.id_pais)        AS paises_y_territorios,
       COUNT(DISTINCT d.id_departamento) AS divisiones_administrativas,
       COUNT(DISTINCT c.id_ciudad)      AS ciudades
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;

-- Pregunta 4 (comprobación) · Qué pasaría SIN DISTINCT: el conteo se infla
-- porque cada fila del JOIN repite al país y a la división.
SELECT co.nombre                 AS continente,
       COUNT(p.id_pais)          AS paises_contados_sin_distinct,
       COUNT(DISTINCT p.id_pais) AS paises_reales
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;

USE geografia;


-- =============================================================================
-- PREPARACIÓN COMÚN · PASOS C2 A C9  (C1 ya se aplicó en el check-in)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Paso común C2
-- Agregar a la tabla de ciudades la superficie en km², con dos decimales.
-- Si se conoce debe ser mayor que cero; si se desconoce queda en NULL.
-- -----------------------------------------------------------------------------
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
      COMMENT 'Superficie en km2 con dos decimales; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);

-- [DESPUÉS]
DESCRIBE ciudad;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'chk_ciudad_superficie';

-- -----------------------------------------------------------------------------
-- Paso común C3
-- Agregar un atributo que indique si el registro está activo o inactivo.
-- Los registros existentes quedan activos y los nuevos activos por defecto.
-- -----------------------------------------------------------------------------
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
      COMMENT '1 = activo, 0 = inactivo';

-- [DESPUÉS] Estructura y estado de los registros existentes
DESCRIBE ciudad;

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo
ORDER BY activo DESC;

-- -----------------------------------------------------------------------------
-- Paso común C4
-- Agregar el año de referencia de las estimaciones; admite NULL si se desconoce.
-- -----------------------------------------------------------------------------
-- [ANTES]
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN anio_referencia YEAR NULL
      COMMENT 'Año de referencia de las estimaciones; NULL = desconocido';

-- [DESPUÉS]
DESCRIBE ciudad;

SELECT COUNT(*) AS ciudades, COUNT(anio_referencia) AS con_anio_de_referencia
FROM ciudad;

-- -----------------------------------------------------------------------------
-- Paso común C5
-- Cambiar a 200 caracteres la longitud máxima del nombre de la ciudad,
-- conservando sus restricciones (NOT NULL, collation y la clave única
-- uk_ciudad_depto_nombre sobre id_departamento + nombre).
-- -----------------------------------------------------------------------------
-- [ANTES]
SELECT COLUMN_NAME, COLUMN_TYPE, CHARACTER_MAXIMUM_LENGTH AS longitud_maxima,
       IS_NULLABLE, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ciudad' AND COLUMN_NAME = 'nombre';

ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- [DESPUÉS] Nueva longitud, mismas restricciones y datos intactos
SELECT COLUMN_NAME, COLUMN_TYPE, CHARACTER_MAXIMUM_LENGTH AS longitud_maxima,
       IS_NULLABLE, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ciudad' AND COLUMN_NAME = 'nombre';

SELECT INDEX_NAME, NON_UNIQUE, SEQ_IN_INDEX, COLUMN_NAME
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ciudad'
  AND INDEX_NAME = 'uk_ciudad_depto_nombre'
ORDER BY SEQ_IN_INDEX;

SELECT COUNT(*) AS ciudades, COUNT(nombre) AS nombres_no_nulos
FROM ciudad;

-- -----------------------------------------------------------------------------
-- Paso común C6
-- Agregar a departamento un atributo temporal «observaciones» (hasta 250
-- caracteres), comprobar que existe y eliminarlo sin perder los demás datos.
-- -----------------------------------------------------------------------------
-- [ANTES]
DESCRIBE departamento;
SELECT COUNT(*) AS divisiones_antes FROM departamento;

ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL
      COMMENT 'Atributo temporal (se elimina en este mismo paso)';

-- [COMPROBACIÓN] El atributo temporal quedó creado
DESCRIBE departamento;

SELECT COLUMN_NAME, COLUMN_TYPE, CHARACTER_MAXIMUM_LENGTH AS longitud_maxima, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'departamento'
  AND COLUMN_NAME = 'observaciones';

ALTER TABLE departamento
  DROP COLUMN observaciones;

-- [DESPUÉS] Estructura original y ningún dato perdido: se compara contra la
-- copia sin cambios (0 filas diferentes y mismo número de filas).
DESCRIBE departamento;

SELECT (SELECT COUNT(*) FROM departamento)                      AS divisiones_despues,
       (SELECT COUNT(*) FROM geografia_original.departamento)   AS divisiones_en_copia_original,
       (SELECT COUNT(*)
        FROM geografia_original.departamento o
        LEFT JOIN departamento d
               ON d.id_departamento   = o.id_departamento
              AND d.id_pais           = o.id_pais
              AND d.codigo_iso3166_2  = o.codigo_iso3166_2
              AND d.codigo_local     <=> o.codigo_local
              AND d.nombre            = o.nombre
              AND d.tipo              = o.tipo
        WHERE d.id_departamento IS NULL)                        AS filas_perdidas_o_distintas;

-- -----------------------------------------------------------------------------
-- Paso común C7
-- Actualizar las diez ciudades de la tabla de datos de práctica con su
-- población y superficie, y año de referencia 2026. No se tocan las demás.
-- Una sola sentencia UPDATE con CASE por código DIVIPOLA; el WHERE limita el
-- cambio exactamente a esos diez códigos.
-- -----------------------------------------------------------------------------
-- [ANTES] Las diez ciudades están sin datos
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

UPDATE ciudad
SET poblacion_estimada = CASE codigo_divipola
        WHEN '05001' THEN 2500000
        WHEN '05088' THEN 550000
        WHEN '76001' THEN 2200000
        WHEN '76109' THEN 310000
        WHEN '76520' THEN 350000
        WHEN '76834' THEN 210000
        WHEN '27001' THEN 130000
        WHEN '19001' THEN 320000
        WHEN '52001' THEN 400000
        WHEN '52356' THEN 115000
    END,
    superficie_km2 = CASE codigo_divipola
        WHEN '05001' THEN 380.00
        WHEN '05088' THEN 150.00
        WHEN '76001' THEN 560.00
        WHEN '76109' THEN 6078.00
        WHEN '76520' THEN 1160.00
        WHEN '76834' THEN 910.00
        WHEN '27001' THEN 3300.00
        WHEN '19001' THEN 512.00
        WHEN '52001' THEN 1100.00
        WHEN '52356' THEN 1700.00
    END,
    anio_referencia = 2026
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356');

-- [DESPUÉS] Las diez ciudades con sus datos
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

-- [CONTROL] Las demás ciudades no cambiaron: 10 con datos y el resto sin datos
SELECT COUNT(*)                  AS ciudades_totales,
       COUNT(poblacion_estimada) AS con_poblacion,
       COUNT(superficie_km2)     AS con_superficie,
       COUNT(anio_referencia)    AS con_anio_de_referencia
FROM ciudad;

-- -----------------------------------------------------------------------------
-- Paso común C8
-- Agregar a la tabla de divisiones administrativas el registro ficticio
-- «Zona de Pruebas» en Colombia: código internacional CO-ZPR, sin código local
-- y tipo «Zona experimental».
-- -----------------------------------------------------------------------------
-- [ANTES]
SELECT COUNT(*) AS divisiones_colombia
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO';

INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');

-- [DESPUÉS]
SELECT d.id_departamento, d.codigo_iso3166_2, d.codigo_local, d.nombre, d.tipo,
       p.nombre AS pais
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE d.codigo_iso3166_2 = 'CO-ZPR';

SELECT COUNT(*) AS divisiones_colombia
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO';

-- -----------------------------------------------------------------------------
-- Paso común C9
-- Agregar a la tabla de ciudades dos registros ficticios asociados con la Zona
-- de Pruebas: Puerto Laboratorio (12000 hab., 40 km²) y Villa Ensayo (8000
-- hab., 25 km²). Sin código DIVIPOLA y con año de referencia 2026.
-- «activo» no se indica: toma el valor por defecto (1) definido en C3.
-- -----------------------------------------------------------------------------
-- [ANTES]
SELECT COUNT(*) AS ciudades_antes FROM ciudad;

INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, anio_referencia)
VALUES ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
       ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Villa Ensayo', 8000, 25.00, 2026);

-- [DESPUÉS]
SELECT c.id_ciudad, c.nombre AS ciudad, c.codigo_divipola, d.nombre AS division,
       c.poblacion_estimada, c.superficie_km2, c.anio_referencia, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ZPR'
ORDER BY c.nombre;

SELECT COUNT(*) AS ciudades_despues FROM ciudad;


-- =============================================================================
-- CONSULTAS DE ANÁLISIS DESPUÉS DE LA PREPARACIÓN COMÚN
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Pregunta 5
-- Presente la mayor y menor población conocida de las ciudades de cada
-- departamento con estimaciones disponibles.
-- Se filtran las ciudades con población NULL: un desconocido no es un mínimo
-- de cero. Los departamentos sin ninguna estimación no aparecen.
-- -----------------------------------------------------------------------------
SELECT d.nombre                    AS departamento,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       MAX(c.poblacion_estimada)   AS mayor_poblacion,
       MIN(c.poblacion_estimada)   AS menor_poblacion
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY d.nombre;

-- -----------------------------------------------------------------------------
-- Pregunta 6
-- Por departamento colombiano: cantidad de ciudades registradas, cuántas tienen
-- población conocida y la suma de esa población.
-- COUNT(columna) ignora los NULL, por eso cuenta solo las ciudades con dato.
-- SUM devuelve NULL (y no 0) cuando ningún valor es conocido: así se distingue
-- «población desconocida» de «población cero».
-- -----------------------------------------------------------------------------
SELECT d.nombre                    AS departamento,
       d.tipo,
       COUNT(c.id_ciudad)          AS ciudades_registradas,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       SUM(c.poblacion_estimada)   AS poblacion_conocida
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
GROUP BY d.id_departamento, d.nombre, d.tipo
ORDER BY d.nombre;

-- Pregunta 6 (apoyo A) · Totales de Colombia para interpretar la suma.
SELECT COUNT(*)                  AS ciudades_registradas,
       COUNT(poblacion_estimada) AS ciudades_con_poblacion,
       SUM(poblacion_estimada)   AS suma_poblacion_conocida
FROM ciudad;

-- Pregunta 6 (apoyo B) · Cobertura por país: solo Colombia tiene ciudades
-- cargadas; Perú y Ecuador tienen divisiones pero ninguna ciudad registrada.
SELECT p.nombre                                  AS pais,
       COUNT(DISTINCT d.id_departamento)         AS divisiones_registradas,
       COUNT(DISTINCT CASE WHEN c.id_ciudad IS NULL
                           THEN d.id_departamento END) AS divisiones_sin_ciudades,
       COUNT(c.id_ciudad)                        AS ciudades_registradas
FROM pais p
JOIN departamento d ON d.id_pais = p.id_pais
LEFT JOIN ciudad c  ON c.id_departamento = d.id_departamento
GROUP BY p.id_pais, p.nombre
ORDER BY p.nombre;

-- Interpretación (Pregunta 6)
--  1) La suma NO es la población de Colombia: solo suma las ciudades que
--     tienen el dato. De las ciudades registradas únicamente las diez del paso
--     C7 (y las dos ficticias del C9) tienen población; las demás son NULL
--     (desconocida, no cero). Además la carga solo trae ciudades «principales
--     de ejemplo», no los 1.122 municipios del país (ver data_geografia.sql).
--  2) Que un departamento (o un país) tenga cero ciudades registradas solo
--     significa que no se cargaron, no que no existan: Perú y Ecuador tienen
--     cero ciudades registradas y es evidente que tienen ciudades. La ausencia
--     de registros es ausencia de información, no ausencia del fenómeno.


-- =============================================================================
-- OPERACIONES DE MANTENIMIENTO
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Pregunta 7
-- Marcar como inactivas las ciudades de Antioquia cuya población todavía sea
-- desconocida (NULL). El departamento se identifica por su código CO-ANT.
-- -----------------------------------------------------------------------------
-- [ANTES] Ciudades de Antioquia y su estado
SELECT c.id_ciudad, c.codigo_divipola, c.nombre, c.poblacion_estimada, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ANT'
ORDER BY c.nombre;

UPDATE ciudad
SET activo = FALSE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND poblacion_estimada IS NULL;

-- [DESPUÉS] Solo cambiaron las de población desconocida
SELECT c.id_ciudad, c.codigo_divipola, c.nombre, c.poblacion_estimada, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ANT'
ORDER BY c.nombre;

-- [CONTROL] En toda la tabla solo hay inactivas las de Antioquia
SELECT activo, COUNT(*) AS ciudades FROM ciudad GROUP BY activo ORDER BY activo DESC;

-- -----------------------------------------------------------------------------
-- Pregunta 8
-- Reactivar las ciudades de Antioquia desactivadas en el requerimiento anterior:
-- Antioquia, inactivas (activo = 0) y con población desconocida.
-- -----------------------------------------------------------------------------
-- [ANTES]
SELECT c.id_ciudad, c.codigo_divipola, c.nombre, c.poblacion_estimada, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ANT'
ORDER BY c.nombre;

UPDATE ciudad
SET activo = TRUE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND activo = FALSE
  AND poblacion_estimada IS NULL;

-- [DESPUÉS]
SELECT c.id_ciudad, c.codigo_divipola, c.nombre, c.poblacion_estimada, c.activo
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ANT'
ORDER BY c.nombre;

-- [CONTROL] Todas las ciudades vuelven a estar activas
SELECT activo, COUNT(*) AS ciudades FROM ciudad GROUP BY activo ORDER BY activo DESC;

-- -----------------------------------------------------------------------------
-- Pregunta 9
-- En una copia desechable de la base, retirar las ciudades de Colombia cuyo
-- nombre comienza por «San» y cuya población es desconocida; documentar los
-- registros afectados y restaurar la copia a su estado anterior.
-- Criterio: «San» es la palabra completa (patrón 'San %'), igual que en la
-- Pregunta 1; «Santa Marta» empieza por las letras «San» pero no es la palabra
-- «San», por eso no se retira (se muestra en la comprobación previa).
-- Todo ocurre en geografia_copia: la base geografia no se modifica.
-- -----------------------------------------------------------------------------

-- Paso 9.1 · Crear la copia desechable (estructura, claves foráneas y datos).
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.continente   LIKE geografia.continente;
CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;

ALTER TABLE geografia_copia.pais
  ADD CONSTRAINT fk_pais_continente FOREIGN KEY (id_continente)
      REFERENCES geografia_copia.continente (id_continente);
ALTER TABLE geografia_copia.departamento
  ADD CONSTRAINT fk_depto_pais FOREIGN KEY (id_pais)
      REFERENCES geografia_copia.pais (id_pais);
ALTER TABLE geografia_copia.ciudad
  ADD CONSTRAINT fk_ciudad_departamento FOREIGN KEY (id_departamento)
      REFERENCES geografia_copia.departamento (id_departamento);

INSERT INTO geografia_copia.continente   SELECT * FROM geografia.continente;
INSERT INTO geografia_copia.pais         SELECT * FROM geografia.pais;
INSERT INTO geografia_copia.departamento SELECT * FROM geografia.departamento;
INSERT INTO geografia_copia.ciudad       SELECT * FROM geografia.ciudad;

USE geografia_copia;

-- [ANTES] Estado de la copia
SELECT COUNT(*) AS ciudades_en_la_copia FROM ciudad;

-- Paso 9.2 · Registros que cumplen la condición (candidatos) y su clasificación.
SELECT c.id_ciudad, c.codigo_divipola, c.nombre AS ciudad, d.nombre AS departamento,
       c.poblacion_estimada,
       CASE WHEN c.nombre LIKE 'San %' THEN 'Palabra San (se retira)'
            ELSE 'Prefijo de otra palabra (se conserva)' END AS clasificacion
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San%'
  AND c.poblacion_estimada IS NULL
ORDER BY c.nombre;

-- Paso 9.3 · Respaldo de los registros que se van a retirar (para poder
-- documentarlos y restaurarlos).
CREATE TABLE respaldo_ciudades_san AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San %'
  AND c.poblacion_estimada IS NULL;

SELECT * FROM respaldo_ciudades_san ORDER BY id_ciudad;

-- Paso 9.4 · Retirar las ciudades (solo en la copia).
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);

-- [DESPUÉS DEL DELETE] Registros afectados: la copia perdió exactamente esas filas
SELECT COUNT(*) AS ciudades_en_la_copia FROM ciudad;

SELECT COUNT(*) AS retiradas_que_siguen_existiendo
FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);

SELECT c.id_ciudad, c.nombre
FROM ciudad c
WHERE c.nombre LIKE 'San%'
ORDER BY c.nombre;

-- Paso 9.5 · Restaurar la copia a su estado anterior.
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, activo, anio_referencia)
SELECT id_ciudad, id_departamento, codigo_divipola, nombre,
       poblacion_estimada, superficie_km2, activo, anio_referencia
FROM respaldo_ciudades_san;

-- [DESPUÉS DE RESTAURAR] Igual que antes y idéntica a la base original
SELECT (SELECT COUNT(*) FROM geografia.ciudad)        AS ciudades_geografia,
       (SELECT COUNT(*) FROM geografia_copia.ciudad)  AS ciudades_copia,
       (SELECT COUNT(*)
        FROM geografia.ciudad g
        LEFT JOIN geografia_copia.ciudad k
               ON k.id_ciudad            = g.id_ciudad
              AND k.id_departamento      = g.id_departamento
              AND k.codigo_divipola     <=> g.codigo_divipola
              AND k.nombre               = g.nombre
              AND k.poblacion_estimada  <=> g.poblacion_estimada
              AND k.superficie_km2      <=> g.superficie_km2
              AND k.activo               = g.activo
              AND k.anio_referencia     <=> g.anio_referencia
        WHERE k.id_ciudad IS NULL)                    AS filas_diferentes;

SELECT c.id_ciudad, c.codigo_divipola, c.nombre, c.poblacion_estimada
FROM ciudad c
WHERE c.nombre LIKE 'San%'
ORDER BY c.nombre;

-- Paso 9.6 · La base de trabajo no se vio afectada en ningún momento.
USE geografia;
SELECT COUNT(*) AS ciudades_en_geografia FROM ciudad;


-- =============================================================================
-- LIMPIEZA · Eliminar las copias auxiliares (ya no son necesarias)
-- Ejecutar solo después de capturar las evidencias de C6, P3, P4 y P9.
-- La base de trabajo geografia se conserva.
-- =============================================================================
DROP DATABASE IF EXISTS geografia_copia;
DROP DATABASE IF EXISTS geografia_original;
SHOW DATABASES LIKE 'geografia%';
