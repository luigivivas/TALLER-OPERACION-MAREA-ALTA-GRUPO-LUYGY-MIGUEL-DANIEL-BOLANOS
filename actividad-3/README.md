# Actividad 3 - El territorio en datos

Bases de Datos, MySQL. Entrega individual.

| | |
|---|---|
| Estudiante | Luygy Ruben Vivas Moreno |
| Grupo | Grupo 04 |
| Integrantes | Micolta Garces Jorge Ivan, Vivas Moreno Luygy Ruben, Estupiñan Valenzuela Erika Alexandra |
| Base de datos | `geografia` (carga original del profesor: [data_geografia.sql](./data_geografia.sql)) |
| Motor | MySQL 8.4.3 con Laragon, cliente `mysql` con `utf8mb4` |
| Script completo | [actividad-3.sql](./actividad-3.sql) |
| Guía de la actividad | <https://github.com/ProfeLucio/BD-2026-2/tree/main/actividad-3> |

En la carpeta `evidencias/` están las capturas. Cada una tiene el nombre del paso o la pregunta a la que pertenece y todas se listan en el índice de abajo.

## Cómo lo corrí

Desde la carpeta `actividad-3`, con Laragon encendido:

```text
mysql -u root --default-character-set=utf8mb4 --table
mysql> SOURCE data_geografia.sql;
mysql> SOURCE actividad-3.sql;
```

Para las capturas no corrí todo de una vez. Fui copiando el script bloque por bloque en el cliente, en el mismo orden que pide la guía, y tomé una captura del resultado de cada bloque. Dentro del script, los bloques de revisión están marcados con `[ANTES]`, `[DESPUÉS]` y `[CONTROL]`.

Orden que seguí:

1. Paso 0: cargar `data_geografia.sql` y dejar una copia sin cambios.
2. Check-in del 27 de noviembre: preguntas 1 y 2 y paso común C1.
3. Preguntas 3 y 4, sobre la copia sin cambios.
4. Pasos comunes C2 a C9.
5. Preguntas 5 y 6.
6. Preguntas 7, 8 y 9.

## Decisiones que tomé

**Columnas nuevas de `ciudad`.** La guía no fija los nombres, así que usé estos:

| Paso | Columna | Definición | Motivo |
|---|---|---|---|
| C1 | `poblacion_estimada` | `INT UNSIGNED NULL` y `CHECK (poblacion_estimada >= 0)` | Entero sin negativos; NULL cuando no se conoce. |
| C2 | `superficie_km2` | `DECIMAL(10,2) NULL` y `CHECK (superficie_km2 > 0)` | Dos decimales exactos; si hay dato tiene que ser mayor que cero. |
| C3 | `activo` | `BOOLEAN NOT NULL DEFAULT TRUE` | Las ciudades que ya existen y las nuevas quedan activas. |
| C4 | `anio_referencia` | `YEAR NULL` | Año de cuatro cifras; NULL si no se conoce. |
| C5 | `nombre` | `VARCHAR(200) NOT NULL` | Pasa de 160 a 200 caracteres y repito el `NOT NULL` para no perderlo. |
| C6 | `departamento.observaciones` | `VARCHAR(250) NULL` | Es temporal: la creo, la reviso y la borro. |

**Criterios que usé en todo el trabajo**

- NULL quiere decir que el dato no se conoce, nunca lo trato como 0. Por eso uso `COUNT(columna)` para contar solo lo que sí tiene dato, `IS NULL` para buscar lo desconocido y dejo que `SUM`, `MAX` y `MIN` ignoren los NULL.
- «Isla» y «San» las interpreté como palabra completa, no como cualquier texto que tenga esas letras. Para eso comparo el nombre con un espacio al principio y al final (`CONCAT(' ', nombre, ' ') LIKE '% Isla %'`, y `'San %'` para el inicio). En las dos preguntas dejé una consulta extra que muestra qué se descartó, por si se prefiere la lectura más amplia.
- Las preguntas 3 y 4 piden la carga original. Antes de aplicar C1 hice una copia (`geografia_original`) con `CREATE TABLE ... LIKE` e `INSERT ... SELECT`, así no tuve que volver a cargar el script del profesor.
- «Zona de Pruebas», «Puerto Laboratorio» y «Villa Ensayo» (pasos C8 y C9) son datos inventados que pide la guía. Como la Zona de Pruebas queda dentro de Colombia, aparece en las preguntas 5 y 6.

## Índice de evidencias

| Paso o pregunta | Qué muestra | Archivo |
|---|---|---|
| Paso 0 | Versión de MySQL y conteos de la carga y de la copia | `00_paso0-carga-y-copia.png` |
| Pregunta 1 | Países y territorios con la palabra «Isla» | `01_pregunta-01.png` |
| Pregunta 1, extra | Las 21 coincidencias de `%Isla%` clasificadas | `01b_pregunta-01-comprobacion.png` |
| Pregunta 2 | Ficha de Buenaventura | `02_pregunta-02.png` |
| Paso C1 | `DESCRIBE` antes y después, restricción y conteo | `03_paso-C1.png` |
| Pregunta 3 | Divisiones de Colombia sin ciudades (sale vacío) | `04_pregunta-03.png` |
| Pregunta 3, extra | Por qué sale vacío | `04b_pregunta-03-comprobacion.png` |
| Pregunta 4 | Países, divisiones y ciudades por continente | `05_pregunta-04.png` |
| Pregunta 4, extra | El conteo inflado sin `DISTINCT` | `05b_pregunta-04-comprobacion.png` |
| Paso C2 | Superficie: antes, después y restricción | `06_paso-C2.png` |
| Paso C3 | Activo: antes, después y conteo | `07_paso-C3.png` |
| Paso C4 | Año de referencia: antes y después | `08_paso-C4.png` |
| Paso C5 | Longitud de `nombre`: antes, después, índice y datos | `09_paso-C5.png` |
| Paso C6 (1/2) | Columna temporal antes y después de crearla | `10a_paso-C6-crear.png` |
| Paso C6 (2/2) | Columna eliminada y datos sin cambios | `10b_paso-C6-eliminar.png` |
| Paso C7 (1/2) | Las diez ciudades antes y el `UPDATE` | `11a_paso-C7-antes.png` |
| Paso C7 (2/2) | Las diez ciudades después y el control | `11b_paso-C7-despues.png` |
| Paso C8 | Registro «Zona de Pruebas» | `12_paso-C8.png` |
| Paso C9 | Las dos ciudades nuevas y el conteo | `13_paso-C9.png` |
| Pregunta 5 | Mayor y menor población por departamento | `14_pregunta-05.png` |
| Pregunta 6 | Ciudades, población conocida y suma por departamento | `15_pregunta-06.png` |
| Pregunta 6, apoyo | Totales de Colombia y cobertura por país | `15b_pregunta-06-apoyo.png` |
| Pregunta 7 | Antioquia antes y después de desactivar | `16_pregunta-07.png` |
| Pregunta 8 | Antioquia antes y después de reactivar | `17_pregunta-08.png` |
| Pregunta 9 (1/3) | Copia creada, candidatas y respaldo | `18a_pregunta-09-antes.png` |
| Pregunta 9 (2/3) | La copia después del `DELETE`: 48 ciudades y solo queda Santa Marta | `18b_pregunta-09-delete.png` |
| Pregunta 9 (3/3) | Restauración y comparación con `geografia` | `18c_pregunta-09-restauracion.png` |

---

## Paso 0 - Carga original y copia sin cambios

![Paso 0](evidencias/00_paso0-carga-y-copia.png)

Importé `data_geografia.sql`, que deja la base `geografia` con cuatro tablas: `continente`, `pais`, `departamento` (las divisiones administrativas) y `ciudad`. Después revisé la versión y cuántos registros hay:

```sql
SELECT VERSION() AS version_mysql, DATABASE() AS base_en_uso;

SELECT (SELECT COUNT(*) FROM continente)   AS continentes,
       (SELECT COUNT(*) FROM pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM ciudad)       AS ciudades;
```

| continentes | paises_y_territorios | divisiones_administrativas | ciudades |
|---:|---:|---:|---:|
| 6 | 249 | 82 | 48 |

Antes de tocar nada hice la copia `geografia_original`, que da los mismos cuatro números (6, 249, 82, 48). La uso en las preguntas 3 y 4 y para comprobar el paso C6.

---

## Check-in: preguntas 1 y 2 y paso C1

### Pregunta 1 - Países y territorios con la palabra «Isla»

![Pregunta 1](evidencias/01_pregunta-01.png)

Busqué la palabra completa. Si le pongo un espacio a cada lado al nombre, el patrón `'% Isla %'` solo encuentra «Isla» como palabra y no «Islas ...» ni «Islandia».

```sql
SELECT nombre AS pais_o_territorio,
       codigo_iso2,
       codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;
```

| pais_o_territorio | codigo_iso2 | codigo_iso3 |
|---|---|---|
| Isla Bouvet | BV | BVT |
| Isla de Man | IM | IMN |
| Isla de Navidad | CX | CXR |
| Isla Norfolk | NF | NFK |

Para ver qué estaba descartando hice otra consulta con el patrón simple `%Isla%`, que trae 21 nombres:

![Pregunta 1, extra](evidencias/01b_pregunta-01-comprobacion.png)

```sql
SELECT nombre AS pais_o_territorio,
       CASE
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Isla %'  THEN 'Palabra Isla (cumple)'
         WHEN CONCAT(' ', nombre, ' ') LIKE '% Islas %' THEN 'Plural Islas (descartada)'
         ELSE 'Parte de otra palabra (descartada)'
       END AS clasificacion
FROM pais
WHERE nombre LIKE '%Isla%'
ORDER BY clasificacion, nombre;
```

De los 21, cuatro tienen la palabra «Isla», dieciséis son «Islas ...» (plural) y uno es «Islandia». Si se quisiera la lectura amplia, bastaría con cambiar el filtro por `nombre LIKE '%Isla%'`.

### Pregunta 2 - Ficha geográfica de Buenaventura

![Pregunta 2](evidencias/02_pregunta-02.png)

La jerarquía va ciudad, departamento, país y continente, así que encadené tres `JOIN` usando las llaves foráneas.

```sql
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
```

| ciudad | codigo_divipola | departamento | pais | continente |
|---|---|---|---|---|
| Buenaventura | 76109 | Valle del Cauca | Colombia | América |

### Paso común C1 - Población estimada

![Paso C1](evidencias/03_paso-C1.png)

`UNSIGNED` evita los negativos y `NULL` deja guardar el caso en que no se conoce la población. Además puse un `CHECK` con nombre para que la regla «mayor o igual a cero» quede escrita en la tabla.

```sql
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT UNSIGNED NULL
      COMMENT 'Poblacion estimada en habitantes; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada >= 0);

DESCRIBE ciudad;
```

Antes la tabla tenía 4 columnas; después aparece `poblacion_estimada | int unsigned | YES | NULL`. Para revisar que la restricción quedó y que las ciudades que ya existían no quedaron en cero:

```sql
SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'chk_ciudad_poblacion';

SELECT COUNT(*) AS ciudades, COUNT(poblacion_estimada) AS con_poblacion_conocida
FROM ciudad;
```

La restricción sale como `chk_ciudad_poblacion | (poblacion_estimada >= 0)` y el conteo da 48 ciudades y 0 con población conocida: las 48 quedan en NULL, no en 0.

---

## Preguntas 3 y 4 - Sobre la carga original

Estas dos las corrí en la copia sin cambios:

```sql
USE geografia_original;
```

### Pregunta 3 - Divisiones de Colombia sin ciudades registradas

![Pregunta 3](evidencias/04_pregunta-03.png)

Con `LEFT JOIN` no se pierde ninguna división. Las que no tienen ciudad quedan con `c.id_ciudad` en NULL y ese NULL es lo que filtro.

```sql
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
```

El resultado es `Empty set`. No es un error: simplemente no hay divisiones de Colombia sin ciudades. Para estar seguro lo comprobé contando las ciudades de cada división:

![Pregunta 3, extra](evidencias/04b_pregunta-03-comprobacion.png)

```sql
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
```

| divisiones_colombia | divisiones_sin_ciudades | minimo_de_ciudades_por_division | maximo_de_ciudades_por_division |
|---:|---:|---:|---:|
| 33 | 0 | 1 | 4 |

Las 33 divisiones tienen entre 1 y 4 ciudades, por eso la consulta no devuelve filas.

### Pregunta 4 - Países, divisiones y ciudades por continente

![Pregunta 4](evidencias/05_pregunta-04.png)

Al encadenar los `JOIN`, cada país se repite por cada una de sus divisiones y cada división por cada ciudad. Por eso cuento con `COUNT(DISTINCT id)`. Los `LEFT JOIN` son para no perder los continentes y países que no tienen divisiones ni ciudades.

```sql
SELECT co.nombre                         AS continente,
       COUNT(DISTINCT p.id_pais)         AS paises_y_territorios,
       COUNT(DISTINCT d.id_departamento) AS divisiones_administrativas,
       COUNT(DISTINCT c.id_ciudad)       AS ciudades
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;
```

| continente | paises_y_territorios | divisiones_administrativas | ciudades |
|---|---:|---:|---:|
| África | 58 | 0 | 0 |
| América | 55 | 82 | 48 |
| Asia | 53 | 0 | 0 |
| Europa | 52 | 0 | 0 |
| Oceanía | 26 | 0 | 0 |
| Antártida | 5 | 0 | 0 |

Las columnas suman 249, 82 y 48, que son los mismos totales del paso 0, o sea que nada se contó dos veces. Solo América tiene divisiones y ciudades porque la carga trae divisiones de Colombia, Perú y Ecuador y ciudades solo de Colombia.

Para ver lo que pasaba sin `DISTINCT` hice esta otra consulta:

![Pregunta 4, extra](evidencias/05b_pregunta-04-comprobacion.png)

```sql
SELECT co.nombre                 AS continente,
       COUNT(p.id_pais)          AS paises_contados_sin_distinct,
       COUNT(DISTINCT p.id_pais) AS paises_reales
FROM continente co
LEFT JOIN pais p         ON p.id_continente   = co.id_continente
LEFT JOIN departamento d ON d.id_pais         = p.id_pais
LEFT JOIN ciudad c       ON c.id_departamento = d.id_departamento
GROUP BY co.id_continente, co.nombre
ORDER BY co.id_continente;
```

América sale con 149 países sin `DISTINCT` en lugar de 55. Son 48 filas de Colombia, 25 de Perú, 24 de Ecuador y 52 países sin divisiones. Después de esto volví a la base de trabajo con `USE geografia;`.

---

## Pasos comunes C2 a C9

En cada paso miré cómo estaba la tabla antes, hice el cambio y volví a mirar.

### Paso C2 - Superficie en km²

![Paso C2](evidencias/06_paso-C2.png)

`DECIMAL(10,2)` guarda dos decimales exactos. Admite NULL cuando no se conoce y, si hay valor, el `CHECK` obliga a que sea mayor que cero.

```sql
ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
      COMMENT 'Superficie en km2 con dos decimales; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);
```

`DESCRIBE ciudad` pasa de 5 a 6 columnas (`superficie_km2 | decimal(10,2) | YES | NULL`) y `CHECK_CONSTRAINTS` muestra `chk_ciudad_superficie` con `(superficie_km2 > 0)`.

### Paso C3 - Activo o inactivo

![Paso C3](evidencias/07_paso-C3.png)

`BOOLEAN` (que en MySQL es un `TINYINT(1)`) con `NOT NULL DEFAULT TRUE`. Al agregar una columna con valor por defecto, MySQL también se lo pone a las filas que ya existían, así que todas quedan activas.

```sql
ALTER TABLE ciudad
  ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
      COMMENT '1 = activo, 0 = inactivo';

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo
ORDER BY activo DESC;
```

| activo | ciudades |
|---:|---:|
| 1 | 48 |

### Paso C4 - Año de referencia

![Paso C4](evidencias/08_paso-C4.png)

```sql
ALTER TABLE ciudad
  ADD COLUMN anio_referencia YEAR NULL
      COMMENT 'Anio de referencia de las estimaciones; NULL = desconocido';
```

Sale `anio_referencia | year | YES | NULL` y las 48 ciudades quedan con el año sin valor (`con_anio_de_referencia = 0`).

### Paso C5 - Nombre de la ciudad a 200 caracteres

![Paso C5](evidencias/09_paso-C5.png)

`MODIFY COLUMN` redefine toda la columna, así que tengo que escribir otra vez el `NOT NULL`; si no, la columna dejaría de ser obligatoria. El juego de caracteres y la collation (`utf8mb4_unicode_ci`) los hereda de la tabla.

```sql
ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;
```

Con `information_schema` revisé la columna antes y después:

| | COLUMN_TYPE | longitud_maxima | IS_NULLABLE | COLLATION_NAME |
|---|---|---:|---|---|
| Antes | varchar(160) | 160 | NO | utf8mb4_unicode_ci |
| Después | varchar(200) | 200 | NO | utf8mb4_unicode_ci |

La clave única `uk_ciudad_depto_nombre (id_departamento, nombre)` sigue igual y las 48 ciudades conservan su nombre (`nombres_no_nulos = 48`).

### Paso C6 - Atributo temporal en departamento

Creé `observaciones`, comprobé que existía y la eliminé. Para demostrar que no se perdió ningún dato comparé `departamento` contra la copia `geografia_original`.

![Paso C6, crear](evidencias/10a_paso-C6-crear.png)

```sql
ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL
      COMMENT 'Atributo temporal (se elimina en este mismo paso)';
```

Después de crearla, `DESCRIBE departamento` muestra `observaciones | varchar(250) | YES` y `information_schema` confirma la longitud de 250.

![Paso C6, eliminar](evidencias/10b_paso-C6-eliminar.png)

```sql
ALTER TABLE departamento
  DROP COLUMN observaciones;
```

Después de eliminarla, `DESCRIBE departamento` vuelve a mostrar las 6 columnas originales. La comparación da `divisiones_despues = 82`, `divisiones_en_copia_original = 82` y `filas_perdidas_o_distintas = 0`.

### Paso C7 - Diez ciudades con población y superficie

Usé un solo `UPDATE` con `CASE` según el código DIVIPOLA, y un `WHERE` que limita el cambio a esos diez códigos para no tocar las demás ciudades. Año de referencia: 2026. El script completo está en el bloque «Paso común C7» de [actividad-3.sql](./actividad-3.sql); aquí va el `UPDATE`:

![Paso C7, antes](evidencias/11a_paso-C7-antes.png)

```sql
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
```

Antes del `UPDATE` las diez ciudades tenían NULL en población, superficie y año. Después quedaron así:

![Paso C7, después](evidencias/11b_paso-C7-despues.png)

| codigo_divipola | nombre | poblacion_estimada | superficie_km2 | anio_referencia |
|---|---|---:|---:|---:|
| 05001 | Medellín | 2500000 | 380.00 | 2026 |
| 05088 | Bello | 550000 | 150.00 | 2026 |
| 19001 | Popayán | 320000 | 512.00 | 2026 |
| 27001 | Quibdó | 130000 | 3300.00 | 2026 |
| 52001 | Pasto | 400000 | 1100.00 | 2026 |
| 52356 | Ipiales | 115000 | 1700.00 | 2026 |
| 76001 | Cali | 2200000 | 560.00 | 2026 |
| 76109 | Buenaventura | 310000 | 6078.00 | 2026 |
| 76520 | Palmira | 350000 | 1160.00 | 2026 |
| 76834 | Tuluá | 210000 | 910.00 | 2026 |

Para controlar que no se tocó nada más: de las 48 ciudades solo 10 tienen población, superficie y año; las otras 38 siguen en NULL.

### Paso C8 - «Zona de Pruebas»

![Paso C8](evidencias/12_paso-C8.png)

El país lo saco con una subconsulta (`codigo_iso2 = 'CO'`) para no escribir su id a mano. El código local queda en NULL.

```sql
INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');
```

| id_departamento | codigo_iso3166_2 | codigo_local | nombre | tipo | pais |
|---:|---|---|---|---|---|
| 83 | CO-ZPR | NULL | Zona de Pruebas | Zona experimental | Colombia |

Las divisiones de Colombia pasan de 33 a 34.

### Paso C9 - Puerto Laboratorio y Villa Ensayo

![Paso C9](evidencias/13_paso-C9.png)

Las dos ciudades se asocian a la Zona de Pruebas buscándola por su código `CO-ZPR`. No les pongo `codigo_divipola` (queda en NULL) y no indico `activo`, porque toma el valor por defecto que definí en C3.

```sql
INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, anio_referencia)
VALUES ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
       ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Villa Ensayo', 8000, 25.00, 2026);
```

| id_ciudad | ciudad | codigo_divipola | division | poblacion_estimada | superficie_km2 | anio_referencia | activo |
|---:|---|---|---|---:|---:|---:|---:|
| 49 | Puerto Laboratorio | NULL | Zona de Pruebas | 12000 | 40.00 | 2026 | 1 |
| 50 | Villa Ensayo | NULL | Zona de Pruebas | 8000 | 25.00 | 2026 | 1 |

Las ciudades pasan de 48 a 50.

---

## Preguntas 5 y 6 - Análisis

### Pregunta 5 - Mayor y menor población conocida por departamento

![Pregunta 5](evidencias/14_pregunta-05.png)

Filtro las ciudades que tienen la población en NULL, porque un dato que no se conoce no puede contar como un mínimo de cero. Así, los departamentos que no tienen ninguna estimación no aparecen, que es lo que pide el enunciado.

```sql
SELECT d.nombre                    AS departamento,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       MAX(c.poblacion_estimada)   AS mayor_poblacion,
       MIN(c.poblacion_estimada)   AS menor_poblacion
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY d.nombre;
```

| departamento | ciudades_con_poblacion | mayor_poblacion | menor_poblacion |
|---|---:|---:|---:|
| Antioquia | 2 | 2500000 | 550000 |
| Cauca | 1 | 320000 | 320000 |
| Chocó | 1 | 130000 | 130000 |
| Nariño | 2 | 400000 | 115000 |
| Valle del Cauca | 4 | 2200000 | 210000 |
| Zona de Pruebas | 2 | 12000 | 8000 |

Solo 6 de las 34 divisiones de Colombia tienen estimaciones. En Cauca y Chocó hay una sola ciudad con dato, por eso el mayor y el menor son el mismo número. La Zona de Pruebas sale porque en C8 la registré como división de Colombia.

### Pregunta 6 - Ciudades, población conocida y suma por departamento

![Pregunta 6](evidencias/15_pregunta-06.png)

Con `LEFT JOIN` me quedan todas las divisiones de Colombia. `COUNT(c.id_ciudad)` cuenta las ciudades registradas y `COUNT(c.poblacion_estimada)` solo las que tienen población, porque `COUNT(columna)` ignora los NULL. Cuando ninguna ciudad tiene dato, `SUM` devuelve NULL y no 0, y eso sirve para distinguir «no se conoce» de «es cero».

```sql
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
```

Salen 34 filas, una por división de Colombia. Las seis que tienen población conocida:

| departamento | tipo | ciudades_registradas | ciudades_con_poblacion | poblacion_conocida |
|---|---|---:|---:|---:|
| Antioquia | Departamento | 4 | 2 | 3050000 |
| Cauca | Departamento | 1 | 1 | 320000 |
| Chocó | Departamento | 1 | 1 | 130000 |
| Nariño | Departamento | 2 | 2 | 515000 |
| Valle del Cauca | Departamento | 4 | 4 | 3070000 |
| Zona de Pruebas | Zona experimental | 2 | 2 | 20000 |

En las otras 28 divisiones hay entre 1 y 3 ciudades registradas, `ciudades_con_poblacion` es 0 y `poblacion_conocida` es NULL (no 0).

Para poder explicar el resultado hice dos consultas más:

![Pregunta 6, apoyo](evidencias/15b_pregunta-06-apoyo.png)

```sql
SELECT COUNT(*)                  AS ciudades_registradas,
       COUNT(poblacion_estimada) AS ciudades_con_poblacion,
       SUM(poblacion_estimada)   AS suma_poblacion_conocida
FROM ciudad;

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
```

| ciudades_registradas | ciudades_con_poblacion | suma_poblacion_conocida |
|---:|---:|---:|
| 50 | 12 | 7105000 |

| pais | divisiones_registradas | divisiones_sin_ciudades | ciudades_registradas |
|---|---:|---:|---:|
| Colombia | 34 | 0 | 50 |
| Ecuador | 24 | 24 | 0 |
| Perú | 25 | 25 | 0 |

**¿Por qué la suma no es la población real de Colombia?**

1. Solo suma 12 de las 50 ciudades registradas. Las otras 38 tienen la población en NULL (no se conoce, no es cero) y `SUM` las ignora. Los 7.105.000 son solo la población de las ciudades que tienen dato.
2. La carga es una muestra. El encabezado de `data_geografia.sql` dice que trae «ciudades principales de ejemplo» y que la carga completa tendría 1.122 municipios; aquí hay 48 ciudades reales. Faltan casi todos los municipios.
3. Entran datos inventados: los 20.000 habitantes de la Zona de Pruebas (paso C9) no son de ningún lugar real.
4. Las cifras son estimaciones puntuales de 2026, no un censo, y la población de un departamento no es solo la de sus ciudades principales. Colombia tiene alrededor de 50 millones de habitantes, muy por encima de 7,1 millones.

**¿Por qué no tener registros no demuestra que un departamento no tenga ciudades?**

1. Perú y Ecuador tienen sus 25 y 24 divisiones sin una sola ciudad registrada y es obvio que sí tienen ciudades. La base solo trae ciudades de Colombia. Cero registros quiere decir «no se cargaron», no «no existen».
2. Los departamentos de Colombia tienen entre 1 y 4 ciudades registradas; Antioquia sale con 4 y tiene más de cien municipios. El número de filas mide cuánta información se cargó, no cuántas ciudades hay en la realidad.
3. En general, un NULL o un conteo en cero describe lo que la base sabe, no lo que existe. Por eso en todas las consultas separé «no se conoce» de «es cero de verdad».

---

## Preguntas 7, 8 y 9 - Mantenimiento

### Pregunta 7 - Desactivar las ciudades de Antioquia con población desconocida

![Pregunta 7](evidencias/16_pregunta-07.png)

Antioquia la identifico por su código `CO-ANT` (una subconsulta me da su `id_departamento`) y filtro las ciudades con `poblacion_estimada IS NULL`. Miro el estado antes y después.

```sql
UPDATE ciudad
SET activo = FALSE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND poblacion_estimada IS NULL;
```

| ciudad | poblacion_estimada | activo antes | activo después |
|---|---:|---:|---:|
| Apartadó | NULL | 1 | 0 |
| Bello | 550000 | 1 | 1 |
| Envigado | NULL | 1 | 0 |
| Medellín | 2500000 | 1 | 1 |

Como control, en toda la tabla quedan 48 ciudades activas y 2 inactivas (Apartadó y Envigado), o sea que ninguna otra cambió.

### Pregunta 8 - Reactivar las ciudades desactivadas

![Pregunta 8](evidencias/17_pregunta-08.png)

Reactivo las ciudades de Antioquia que están inactivas y con población desconocida, que son justo las que dejó la pregunta 7 (antes de ella todas estaban activas por el paso C3).

```sql
UPDATE ciudad
SET activo = TRUE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND activo = FALSE
  AND poblacion_estimada IS NULL;
```

Apartadó y Envigado vuelven a `activo = 1`. En el control las 50 ciudades quedan activas (`activo = 1` con 50).

### Pregunta 9 - Retirar y restaurar las ciudades «San» en una copia

Todo esto pasa en la base `geografia_copia`; la base `geografia` no se toca.

**9.1 Crear la copia.** Copié la estructura, las llaves foráneas y los datos de las cuatro tablas, con el estado actual (ya con C1 a C9). El código completo está en el bloque «Paso 9.1» del script y empieza así:

```sql
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.continente   LIKE geografia.continente;
CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;
-- (llaves foráneas e INSERT ... SELECT de las cuatro tablas, ver el script)
```

**9.2 Candidatas.** La condición es: ciudad de Colombia, nombre que empieza por la palabra «San» y población en NULL. La consulta también muestra por qué Santa Marta no se retira: empieza con las letras «San» pero no es la palabra «San».

![Pregunta 9, antes](evidencias/18a_pregunta-09-antes.png)

```sql
USE geografia_copia;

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
```

| id_ciudad | codigo_divipola | ciudad | departamento | poblacion_estimada | clasificacion |
|---:|---|---|---|---|---|
| 43 | 88001 | San Andrés | Archipiélago de San Andrés, Providencia y Santa Catalina | NULL | Palabra San (se retira) |
| 46 | 95001 | San José del Guaviare | Guaviare | NULL | Palabra San (se retira) |
| 23 | 47001 | Santa Marta | Magdalena | NULL | Prefijo de otra palabra (se conserva) |

**9.3 Respaldo.** Antes de borrar guardé los registros completos en `respaldo_ciudades_san`. Esa tabla sirve para documentar qué se afectó y para restaurarlo después.

```sql
CREATE TABLE respaldo_ciudades_san AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San %'
  AND c.poblacion_estimada IS NULL;
```

| id_ciudad | id_departamento | codigo_divipola | nombre | poblacion_estimada | superficie_km2 | activo | anio_referencia |
|---:|---:|---|---|---|---|---:|---|
| 43 | 28 | 88001 | San Andrés | NULL | NULL | 1 | NULL |
| 46 | 17 | 95001 | San José del Guaviare | NULL | NULL | 1 | NULL |

**9.4 Retirar.** El `DELETE` usa las llaves primarias que están en el respaldo, así que borra exactamente esos dos registros.

![Pregunta 9, DELETE](evidencias/18b_pregunta-09-delete.png)

```sql
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);
```

Se borran 2 registros, los dos que están en el respaldo. En la captura se ve que la copia pasa de 50 a 48 ciudades, que las retiradas ya no existen (`retiradas_que_siguen_existiendo = 0`) y que entre las que empiezan por «San» solo queda Santa Marta.

**9.5 Restaurar.** Volví a insertar los registros desde el respaldo con los mismos valores, incluida la llave primaria, y comparé la copia contra `geografia`.

![Pregunta 9, restauración](evidencias/18c_pregunta-09-restauracion.png)

```sql
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, activo, anio_referencia)
SELECT id_ciudad, id_departamento, codigo_divipola, nombre,
       poblacion_estimada, superficie_km2, activo, anio_referencia
FROM respaldo_ciudades_san;
```

| ciudades_geografia | ciudades_copia | filas_diferentes |
|---:|---:|---:|
| 50 | 50 | 0 |

La copia vuelve a tener 50 ciudades y 0 filas diferentes frente a `geografia`. Para comparar uso `<=>`, que trata dos NULL como iguales. Las tres ciudades que empiezan por «San» están otra vez, y `geografia` sigue con sus 50 ciudades porque nunca la modifiqué.

**Limpieza.** Cuando ya tenía todas las capturas, borré las dos copias auxiliares (`geografia_copia` y `geografia_original`) con `DROP DATABASE`. La base `geografia` se queda.
