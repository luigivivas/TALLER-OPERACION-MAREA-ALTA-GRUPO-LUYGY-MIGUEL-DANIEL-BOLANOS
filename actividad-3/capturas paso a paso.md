capturas paso a paso - actividad 3

estas son mis notas de como fui haciendo la actividad, paso por paso. en cada uno pongo que hace, que se logró, el código y unas notas de que hace cada parte del código. las capturas son las mismas que están en la carpeta evidencias/.

como saqué cada captura: abrí el script actividad-3.sql, copié el pedazo que le tocaba a cada paso y lo corrí en mysql (en cada paso pongo las líneas del script). antes de cada una limpiaba la pantalla con `\! cls`, y la captura la hice con win + shift + s.

1. encender laragon

primeros encendemos laragon o xampp, estos son los gestores de bases de datos que usamos en clase, y inicializamos todo (por ahora solo necesitamos que mysql esté encendido).

![alt text](image.png)

2. abrir la terminal desde laragon

luego abrimos la terminal desde laragon.

![alt text](image-1.png)

3. entrar a la carpeta de la actividad

vamos a entrar directo a nuestro repositorio con este comando:

```
cd "C:\Users\USUARIO\Downloads\TALLER-OPERACI-N-MAREA-ALTA-GRUPO-LUYGY-DANIEL-DANIEL-BOLA-OS\actividad-3"
```

- cd: cambia de carpeta. lo hacemos para que mysql encuentre los archivos .sql que tenemos ahí.

![alt text](image-2.png)

4. entrar a mysql

en esta ocasión vamos a entrar con el usuario root para no tener problemas de permisos. esto solo lo hacemos en este espacio de pruebas, ya en lo laboral no es recomendable.

```
mysql -u root --default-character-set=utf8mb4 --table
```

- -u root: entrar con el usuario root.
- --default-character-set=utf8mb4: para que se vean bien las tildes y la ñ.
- --table: para que los resultados salgan en tablitas.

![alt text](image-3.png)

5. cargar la base con el script del profe

listo, cuando la consola ya nos muestre que estamos dentro de mysql, ejecutamos el script que nos dio el profe en github: https://github.com/ProfeLucio/BD-2026-2/tree/main/actividad-3

hay que tener en cuenta que este archivo lo tenemos que haber bajado del github y haberlo puesto en nuestra carpeta, para que cuando lo corramos se ejecute todo el contenido. el script, dicho de forma no técnica, es una serie de instrucciones ya diseñadas que se ejecutan de una, nos ahorra tener que escribir lo mismo a mano. en este caso crea una base de datos que ya está comprobada.

```
source data_geografia.sql
use geografia;
```

- source: le dice a mysql que lea y ejecute un archivo sql.
- use geografia;: le dice con cual base vamos a trabajar.

![alt text](image-4.png)

![paso 0](evidencias/00_paso0-carga-y-copia.png)

script: líneas 39 a 70 de actividad-3.sql

qué hace: primero mira la versión de mysql y cuántos datos trae la base. después saca una copia que se llama geografia_original antes de cambiar nada, porque las preguntas 3 y 4 piden trabajar con los datos originales.

qué se logró: versión 8.4.3 y los mismos números en la base y en la copia: 6 continentes, 249 países, 82 divisiones y 48 ciudades.

```
SELECT VERSION() AS version_mysql, DATABASE() AS base_en_uso;

SELECT (SELECT COUNT(*) FROM continente)   AS continentes,
       (SELECT COUNT(*) FROM pais)         AS paises_y_territorios,
       (SELECT COUNT(*) FROM departamento) AS divisiones_administrativas,
       (SELECT COUNT(*) FROM ciudad)       AS ciudades;

CREATE DATABASE geografia_original CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE TABLE geografia_original.pais LIKE geografia.pais;
INSERT INTO geografia_original.pais SELECT * FROM geografia.pais;
```

notas del código:
- VERSION() nos dice la versión de mysql y DATABASE() la base que estamos usando.
- COUNT(*) cuenta las filas de una tabla. lo metí entre paréntesis para sacar los cuatro conteos en una sola fila.
- AS le pone un nombre a la columna del resultado.
- CREATE DATABASE crea la base nueva (la copia).
- CREATE TABLE ... LIKE copia la estructura de una tabla.
- INSERT ... SELECT copia los datos de una tabla a otra. esto se repite con las 4 tablas (continente, pais, departamento y ciudad), el código completo está en el script.

pregunta 1 - países con la palabra «Isla»

![pregunta 1](evidencias/01_pregunta-01.png)

script: líneas 85 a 92

qué hace: busca los países y territorios que tengan la palabra «Isla» en el nombre. yo la tomé como palabra completa, o sea que no cuenta «Islas ...» ni «Islandia».

qué se logró: salen 4 filas: Isla Bouvet, Isla de Man, Isla de Navidad e Isla Norfolk.

```
SELECT nombre AS pais_o_territorio, codigo_iso2, codigo_iso3
FROM pais
WHERE CONCAT(' ', nombre, ' ') LIKE '% Isla %'
ORDER BY nombre;
```

notas del código:
- SELECT escoge las columnas que queremos ver y FROM pais dice de cual tabla.
- CONCAT(' ', nombre, ' ') le pega un espacio al principio y otro al final del nombre.
- LIKE '% Isla %' busca textos que tengan « Isla » con espacios a los lados. el % significa «lo que sea». así solo encuentra la palabra sola.
- ORDER BY nombre los ordena alfabéticamente.

pregunta 1 - comprobación de lo que descarté

![pregunta 1 comprobación](evidencias/01b_pregunta-01-comprobacion.png)

script: líneas 94 a 104

qué hace: muestra todos los nombres que tienen las letras «Isla» y marca cuales cumplen y cuales se descartaron.

qué se logró: salen 21 filas: 4 cumplen, 16 son «Islas ...» (plural) y 1 es «Islandia». así se ve que la búsqueda de arriba está bien.

```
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

notas del código:
- LIKE '%Isla%' trae todo lo que tenga esas letras en cualquier parte.
- CASE WHEN ... THEN ... ELSE ... END es un «si pasa esto, pon esto». aquí clasifica cada nombre.

pregunta 2 - ficha geográfica de Buenaventura

![pregunta 2](evidencias/02_pregunta-02.png)

script: líneas 107 a 121

qué hace: junta las 4 tablas para mostrar de una vez la ciudad, su código divipola, el departamento, el país y el continente.

qué se logró: una sola fila: Buenaventura, 76109, Valle del Cauca, Colombia, América.

```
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

notas del código:
- c, d, p y co son apodos (alias) de las tablas para no escribir el nombre completo.
- JOIN ... ON une dos tablas usando la llave que tienen en común. van en cadena: ciudad → departamento → país → continente.
- WHERE c.nombre = 'Buenaventura' deja solo esa ciudad.

paso C1 - columna de población estimada

![paso C1](evidencias/03_paso-C1.png)

script: líneas 124 a 146

qué hace: le agrega a la tabla ciudad la columna poblacion_estimada: un número entero que no puede ser negativo y que puede quedar vacío cuando no se conoce la población.

qué se logró: el DESCRIBE pasa de 4 a 5 columnas, la regla chk_ciudad_poblacion queda guardada y las 48 ciudades quedan sin dato (en NULL, no en cero).

```
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT UNSIGNED NULL
      COMMENT 'Poblacion estimada en habitantes; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada >= 0);

DESCRIBE ciudad;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'chk_ciudad_poblacion';

SELECT COUNT(*) AS ciudades, COUNT(poblacion_estimada) AS con_poblacion_conocida
FROM ciudad;
```

notas del código:
- DESCRIBE muestra las columnas de una tabla. lo usamos antes y después para comparar.
- ALTER TABLE ... ADD COLUMN agrega una columna a una tabla que ya existe.
- INT UNSIGNED es un entero sin negativos. NULL quiere decir que puede estar vacío, o sea «no se conoce».
- ADD CONSTRAINT ... CHECK (poblacion_estimada >= 0) pone una regla con nombre: el número tiene que ser mayor o igual a cero.
- information_schema es donde mysql guarda información de sus propias tablas. ahí confirmamos que la regla existe.
- COUNT(*) cuenta todas las filas y COUNT(poblacion_estimada) solo las que no están en NULL. por eso da 48 y 0.

pregunta 3 - divisiones de Colombia sin ciudades

![pregunta 3](evidencias/04_pregunta-03.png)

script: líneas 152 a 170

qué hace: busca los departamentos de Colombia que no tengan ninguna ciudad registrada. se hace sobre la copia geografia_original.

qué se logró: sale Empty set, o sea cero filas. no es un error, es que todos los departamentos de Colombia sí tienen ciudades (se comprueba en el siguiente paso).

```
USE geografia_original;

SELECT d.id_departamento, d.codigo_iso3166_2, d.nombre AS division_administrativa, d.tipo
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
  AND c.id_ciudad IS NULL
ORDER BY d.nombre;
```

notas del código:
- USE geografia_original; cambia a la copia.
- LEFT JOIN es como el JOIN pero no pierde las filas de la izquierda: si un departamento no tiene ciudad, igual aparece, con la ciudad en NULL.
- c.id_ciudad IS NULL se queda solo con esos casos, los que no tienen ciudad.
- p.codigo_iso2 = 'CO' limita a Colombia.

pregunta 3 - comprobación

![pregunta 3 comprobación](evidencias/04b_pregunta-03-comprobacion.png)

script: líneas 172 a 183

qué hace: cuenta cuántas ciudades tiene cada departamento de Colombia y saca el mínimo y el máximo.

qué se logró: 33 divisiones, 0 sin ciudades, mínimo 1 y máximo 4 ciudades. por eso la pregunta 3 no devuelve nada.

```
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

notas del código:
- la parte de adentro (entre paréntesis) cuenta las ciudades de cada departamento. GROUP BY agrupa por departamento.
- la parte de afuera usa ese resultado: MIN y MAX sacan el menor y el mayor, y SUM(x.n = 0) cuenta cuantos departamentos tienen cero ciudades.

pregunta 4 - países, divisiones y ciudades por continente

![pregunta 4](evidencias/05_pregunta-04.png)

script: líneas 186 a 203

qué hace: cuenta por continente cuántos países, divisiones administrativas y ciudades hay, sin contar nada dos veces.

qué se logró: 6 continentes. América sale con 55 países, 82 divisiones y 48 ciudades. los totales suman 249, 82 y 48, igual que en el paso 0.

```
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

notas del código:
- al unir tantas tablas, un país se repite una vez por cada ciudad que tenga. por eso se usa COUNT(DISTINCT ...), que cuenta cada uno una sola vez.
- los LEFT JOIN son para que no desaparezcan los continentes o países que no tienen divisiones ni ciudades.
- GROUP BY agrupa por continente.

pregunta 4 - comprobación sin DISTINCT

![pregunta 4 comprobación](evidencias/05b_pregunta-04-comprobacion.png)

script: líneas 205 a 215

qué hace: hace el mismo conteo de países pero sin DISTINCT, para ver el error que se evita.

qué se logró: América sale con 149 países contados cuando en realidad son 55. los demás continentes no cambian porque no tienen divisiones. ahí se ve para qué sirve el DISTINCT. al final de este bloque volvemos a la base de trabajo con USE geografia;.

```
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

notas del código:
- es la misma consulta de antes, pero con dos columnas: una sin DISTINCT (se infla) y otra con DISTINCT (la real).

paso C2 - superficie en km²

![paso C2](evidencias/06_paso-C2.png)

script: líneas 225 a 243

qué hace: agrega la columna superficie_km2 a ciudad, con dos decimales. si tiene valor tiene que ser mayor que cero, y si no se conoce queda vacía.

qué se logró: el DESCRIBE pasa de 5 a 6 columnas, con superficie_km2 decimal(10,2), y aparece la regla chk_ciudad_superficie.

```
ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL
      COMMENT 'Superficie en km2 con dos decimales; NULL = desconocida',
  ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);
```

notas del código:
- DECIMAL(10,2) es un número con 2 decimales y hasta 10 dígitos en total.
- CHECK (superficie_km2 > 0) obliga a que sea mayor que cero (si no es NULL).

paso C3 - activo o inactivo

![paso C3](evidencias/07_paso-C3.png)

script: líneas 246 a 263

qué hace: agrega la columna activo para saber si una ciudad está activa (1) o inactiva (0). todas las que ya existen y las nuevas quedan activas.

qué se logró: aparece activo tinyint(1) con valor por defecto 1, y las 48 ciudades quedan con activo = 1.

```
ALTER TABLE ciudad
  ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE
      COMMENT '1 = activo, 0 = inactivo';

SELECT activo, COUNT(*) AS ciudades
FROM ciudad
GROUP BY activo
ORDER BY activo DESC;
```

notas del código:
- BOOLEAN es un sí/no, mysql lo guarda como tinyint(1).
- NOT NULL significa que es obligatorio, no puede quedar vacío.
- DEFAULT TRUE le pone 1 (activo) por defecto, incluso a las filas que ya existían.
- el SELECT de abajo cuenta cuántas ciudades hay en cada estado.

paso C4 - año de referencia

![paso C4](evidencias/08_paso-C4.png)

script: líneas 266 a 280

qué hace: agrega la columna anio_referencia, un año de 4 cifras que puede quedar vacío.

qué se logró: pasa de 7 a 8 columnas, con anio_referencia year, y las 48 ciudades quedan sin año (0 con valor).

```
ALTER TABLE ciudad
  ADD COLUMN anio_referencia YEAR NULL
      COMMENT 'Anio de referencia de las estimaciones; NULL = desconocido';
```

notas del código:
- YEAR es un tipo que guarda solo el año (4 cifras).
- NULL deja que quede vacío cuando no se sabe.

paso C5 - nombre de la ciudad a 200 caracteres

![paso C5](evidencias/09_paso-C5.png)

script: líneas 283 a 310

qué hace: cambia el tamaño máximo del nombre de la ciudad de 160 a 200 caracteres, sin perder las reglas que ya tenía.

qué se logró: nombre pasa de varchar(160) a varchar(200) y sigue siendo obligatorio. el índice único uk_ciudad_depto_nombre sigue igual y los 48 nombres siguen ahí.

```
ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;
```

notas del código:
- MODIFY COLUMN cambia una columna que ya existe.
- hay que volver a escribir NOT NULL, porque si no se escribe, la columna dejaría de ser obligatoria.
- antes y después se revisa con information_schema.COLUMNS (el tipo y el tamaño) y con information_schema.STATISTICS (los índices).

paso C6 - columna temporal en departamento (crear)

![paso C6 crear](evidencias/10a_paso-C6-crear.png)

script: líneas 317 a 331

qué hace: agrega una columna temporal observaciones (hasta 250 caracteres) a departamento para comprobar que existe.

qué se logró: departamento pasa de 6 a 7 columnas y information_schema confirma varchar(250).

```
ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL
      COMMENT 'Atributo temporal (se elimina en este mismo paso)';
```

notas del código:
- es el mismo ADD COLUMN de antes, solo que ahora en la tabla departamento.
- VARCHAR(250) es texto de hasta 250 caracteres.

paso C6 - columna temporal en departamento (eliminar)

![paso C6 eliminar](evidencias/10b_paso-C6-eliminar.png)

script: líneas 333 a 351

qué hace: elimina la columna temporal y comprueba que no se perdió ningún dato, comparando contra la copia original.

qué se logró: departamento vuelve a tener sus 6 columnas. la comparación da 82 filas en las dos y 0 filas perdidas o distintas.

```
ALTER TABLE departamento
  DROP COLUMN observaciones;
```

notas del código:
- DROP COLUMN borra una columna.
- la comparación del script usa un LEFT JOIN entre geografia_original.departamento y departamento: si alguna fila de la copia no aparece en la tabla actual, la cuenta como perdida. el <=> sirve para comparar valores que pueden ser NULL.

paso C7 - población y superficie de 10 ciudades (antes)

![paso C7 antes](evidencias/11a_paso-C7-antes.png)

script: líneas 360 a 392

qué hace: primero muestra las 10 ciudades sin datos y después les carga la población, la superficie y el año 2026 con un solo UPDATE.

qué se logró: las 10 ciudades aparecen con NULL en las tres columnas y el UPDATE dice Rows matched: 10  Changed: 10.

```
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

notas del código:
- UPDATE ... SET cambia datos que ya existen.
- CASE codigo_divipola WHEN '05001' THEN ... le da a cada ciudad su valor según su código.
- el WHERE ... IN (...) es el más importante: limita el cambio solo a esos 10 códigos, así las otras 38 ciudades no se tocan.

paso C7 - población y superficie de 10 ciudades (después)

![paso C7 después](evidencias/11b_paso-C7-despues.png)

script: líneas 394 a 405

qué hace: vuelve a mostrar las 10 ciudades, ya con sus datos, y hace un control para ver que no se tocó nada más.

qué se logró: las 10 ciudades con sus datos (por ejemplo Medellín 2500000, 380.00, 2026). el control da 48 ciudades en total y solo 10 con población, superficie y año.

```
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

SELECT COUNT(*) AS ciudades_totales,
       COUNT(poblacion_estimada) AS con_poblacion,
       COUNT(superficie_km2)     AS con_superficie,
       COUNT(anio_referencia)    AS con_anio_de_referencia
FROM ciudad;
```

notas del código:
- el primer SELECT es el mismo del «antes», para comparar.
- el segundo cuenta cuántas ciudades tienen cada dato. COUNT(columna) solo cuenta las que no son NULL.

paso C8 - agregar la «Zona de Pruebas»

![paso C8](evidencias/12_paso-C8.png)

script: líneas 408 a 433

qué hace: agrega a Colombia una división inventada que se llama «Zona de Pruebas», con código CO-ZPR y tipo «Zona experimental».

qué se logró: aparece la fila con id 83 y las divisiones de Colombia pasan de 33 a 34.

```
INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');
```

notas del código:
- INSERT INTO ... VALUES agrega una fila nueva.
- el (SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO') busca el id de Colombia, para no escribirlo a mano.
- NULL en codigo_local porque no tiene código local.

paso C9 - agregar dos ciudades inventadas

![paso C9](evidencias/13_paso-C9.png)

script: líneas 436 a 460

qué hace: agrega Puerto Laboratorio y Villa Ensayo a la Zona de Pruebas, con su población, superficie y año 2026.

qué se logró: las ciudades pasan de 48 a 50. quedan con id 49 y 50, sin código divipola y con activo = 1 por el valor por defecto del paso C3.

```
INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, anio_referencia)
VALUES ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
       ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
        NULL, 'Villa Ensayo', 8000, 25.00, 2026);
```

notas del código:
- un solo INSERT con dos grupos de valores separados por coma agrega las dos filas.
- el SELECT id_departamento ... 'CO-ZPR' busca la Zona de Pruebas por su código.
- no se escribe activo, entonces toma el 1 que dejamos por defecto.

pregunta 5 - mayor y menor población por departamento

![pregunta 5](evidencias/14_pregunta-05.png)

script: líneas 468 a 482

qué hace: por cada departamento que tenga ciudades con población conocida, saca la mayor y la menor.

qué se logró: salen 6 departamentos: Antioquia, Cauca, Chocó, Nariño, Valle del Cauca y Zona de Pruebas. en Cauca y Chocó el mayor y el menor son iguales porque solo hay una ciudad con dato.

```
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

notas del código:
- MAX y MIN sacan el mayor y el menor valor de cada grupo.
- WHERE ... IS NOT NULL descarta las ciudades sin población, porque un dato que no se conoce no es un cero.
- GROUP BY agrupa por departamento, así que los departamentos sin ninguna ciudad con dato no aparecen.

pregunta 6 - ciudades, población conocida y suma por departamento

![pregunta 6](evidencias/15_pregunta-06.png)

script: líneas 485 a 502

qué hace: para cada departamento de Colombia muestra cuántas ciudades tiene, cuántas tienen población conocida y la suma de esa población.

qué se logró: 34 filas, una por división. solo 6 tienen población (Antioquia 3050000, Cauca 320000, Chocó 130000, Nariño 515000, Valle del Cauca 3070000 y Zona de Pruebas 20000). en los otros 28 la suma sale NULL, no cero.

```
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

notas del código:
- COUNT(c.id_ciudad) cuenta las ciudades registradas y COUNT(c.poblacion_estimada) solo las que tienen población.
- SUM suma la población. si ninguna tiene dato, devuelve NULL y no 0, y eso es lo que queremos para diferenciar «no se sabe» de «cero».
- el LEFT JOIN hace que salgan todas las divisiones, incluso las que no tengan población.

pregunta 6 - apoyo para explicar la suma

![pregunta 6 apoyo](evidencias/15b_pregunta-06-apoyo.png)

script: líneas 504 a 521

qué hace: dos consultas de apoyo para explicar por qué la suma no es la población real de Colombia y por qué que no haya registros no quiere decir que no existan ciudades.

qué se logró: el total es 50 ciudades, solo 12 con población y la suma da 7105000. además, Perú (25 divisiones) y Ecuador (24) salen con 0 ciudades registradas aunque obviamente sí tienen.

```
SELECT COUNT(*) AS ciudades_registradas,
       COUNT(poblacion_estimada) AS ciudades_con_poblacion,
       SUM(poblacion_estimada)   AS suma_poblacion_conocida
FROM ciudad;

SELECT p.nombre AS pais,
       COUNT(DISTINCT d.id_departamento) AS divisiones_registradas,
       COUNT(DISTINCT CASE WHEN c.id_ciudad IS NULL
                           THEN d.id_departamento END) AS divisiones_sin_ciudades,
       COUNT(c.id_ciudad) AS ciudades_registradas
FROM pais p
JOIN departamento d ON d.id_pais = p.id_pais
LEFT JOIN ciudad c  ON c.id_departamento = d.id_departamento
GROUP BY p.id_pais, p.nombre
ORDER BY p.nombre;
```

notas del código:
- la primera consulta da los totales de toda la tabla.
- la segunda agrupa por país y cuenta las divisiones que no tienen ninguna ciudad. el CASE se usa para contar solo esas.
- la respuesta corta: la suma solo cuenta 12 de las 50 ciudades (las otras están en NULL), la base es una muestra y no trae todos los municipios, y tiene datos inventados. y que no haya registros solo quiere decir que no se cargaron.

pregunta 7 - desactivar ciudades de Antioquia sin población

![pregunta 7](evidencias/16_pregunta-07.png)

script: líneas 539 a 564

qué hace: marca como inactivas (0) las ciudades de Antioquia que no tienen población conocida.

qué se logró: el UPDATE cambió 2 filas: Apartadó y Envigado pasan de 1 a 0. Bello y Medellín siguen activas. el control da 48 activas y 2 inactivas.

```
UPDATE ciudad
SET activo = FALSE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND poblacion_estimada IS NULL;
```

notas del código:
- SET activo = FALSE pone el 0.
- el (SELECT id_departamento ... 'CO-ANT') busca el id de Antioquia por su código.
- AND poblacion_estimada IS NULL hace que solo cambien las que no tienen población.

pregunta 8 - reactivar las ciudades

![pregunta 8](evidencias/17_pregunta-08.png)

script: líneas 567 a 593

qué hace: vuelve a activar las ciudades de Antioquia que estaban inactivas y sin población, o sea las que desactivamos en la pregunta 7.

qué se logró: Apartadó y Envigado vuelven a 1 y las 50 ciudades quedan activas.

```
UPDATE ciudad
SET activo = TRUE
WHERE id_departamento = (SELECT id_departamento FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-ANT')
  AND activo = FALSE
  AND poblacion_estimada IS NULL;
```

notas del código:
- es lo contrario de la pregunta 7: SET activo = TRUE.
- AND activo = FALSE hace que solo se toquen las que están inactivas.

pregunta 9 - retirar y restaurar las ciudades «San» (preparar la copia)

script: líneas 606 a 630 (esta parte no tiene captura)

qué hace: crea una copia desechable de la base que se llama geografia_copia, con las 4 tablas y todos los datos actuales. la pregunta 9 borra datos, y por eso se hace en una copia y no en la base buena.

```
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE TABLE geografia_copia.ciudad LIKE geografia.ciudad;
INSERT INTO geografia_copia.ciudad SELECT * FROM geografia.ciudad;
USE geografia_copia;
```

notas del código:
- DROP DATABASE IF EXISTS borra la copia si ya existía de antes, para empezar limpio.
- lo demás es igual que en el paso 0 (CREATE TABLE ... LIKE e INSERT ... SELECT), repetido con las 4 tablas. el código completo está en el script.
- USE geografia_copia; es importante: a partir de ahí todo lo que hagamos es en la copia.

pregunta 9 - candidatas y respaldo

![pregunta 9 antes](evidencias/18a_pregunta-09-antes.png)

script: líneas 632 a 659

qué hace: muestra cuáles ciudades de Colombia empiezan por «San» y no tienen población, y guarda una copia de esas filas en una tabla de respaldo antes de borrar.

qué se logró: la copia tiene 50 ciudades. las candidatas son San Andrés y San José del Guaviare. Santa Marta empieza con las letras «San» pero no es la palabra «San», entonces se conserva. el respaldo queda con 2 filas.

```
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

CREATE TABLE respaldo_ciudades_san AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais         = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San %'
  AND c.poblacion_estimada IS NULL;
```

notas del código:
- LIKE 'San %' busca nombres que empiecen por la palabra «San» seguida de un espacio. por eso Santa Marta no entra.
- CREATE TABLE ... AS SELECT crea una tabla nueva con el resultado de una consulta. c.* trae todas las columnas.
- el respaldo sirve para saber qué se borró y para poder restaurarlo.

pregunta 9 - borrar las ciudades

![pregunta 9 delete](evidencias/18b_pregunta-09-delete.png)

script: líneas 661 a 675

qué hace: borra de la copia las ciudades que están en el respaldo.

qué se logró: la copia pasa de 50 a 48 ciudades, las retiradas ya no existen (retiradas_que_siguen_existiendo = 0) y entre las que empiezan por «San» solo queda Santa Marta.

```
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM respaldo_ciudades_san);
```

notas del código:
- DELETE FROM borra filas.
- el WHERE id_ciudad IN (SELECT ...) borra exactamente las filas cuyo id está en el respaldo, ni una más.
- ojo: sin el WHERE esto borraría toda la tabla.

pregunta 9 - restaurar la copia

![pregunta 9 restauración](evidencias/18c_pregunta-09-restauracion.png)

script: líneas 677 a 707

qué hace: vuelve a insertar las ciudades borradas desde el respaldo y compara la copia contra la base original.

qué se logró: el INSERT dice 2 rows affected. la comparación da 50 ciudades en geografia, 50 en la copia y 0 filas diferentes. las tres ciudades «San...» están de nuevo, y geografia sigue con sus 50 ciudades porque nunca la tocamos.

```
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, activo, anio_referencia)
SELECT id_ciudad, id_departamento, codigo_divipola, nombre,
       poblacion_estimada, superficie_km2, activo, anio_referencia
FROM respaldo_ciudades_san;
```

notas del código:
- INSERT INTO ... SELECT mete de nuevo las filas del respaldo con los mismos valores, incluido el id.
- la comparación del script usa <=> que compara bien aunque haya NULL, y cuenta cuántas filas de geografia no tienen una igual en la copia. da 0.
- al final USE geografia; nos devuelve a la base buena.

script: líneas 715 a 717 (sin captura)

qué hace: borra las dos copias que ya no sirven (geografia_copia y geografia_original) y deja solo geografia.

qué se logró: al final SHOW DATABASES LIKE 'geografia%' muestra solamente geografia.

```
DROP DATABASE IF EXISTS geografia_copia;
DROP DATABASE IF EXISTS geografia_original;
SHOW DATABASES LIKE 'geografia%';
```

notas del código:
- DROP DATABASE borra una base completa. por eso se hace de último, cuando ya tenemos todas las capturas.
- SHOW DATABASES LIKE 'geografia%' lista las bases cuyo nombre empieza por «geografia».
