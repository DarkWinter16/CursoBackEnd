/* Comprobar la existencia de las tablas t1 y t2, eliminandolas si existen */

drop table if exists t1, t2;

create temporary table t1 (c1 int not null, c2 int not null, c3 int not null);
create temporary table t2 (c1 int not null, c2 int not null, c3 int not null);

insert into t1 values (1, 2, 3), (2, 2, 2), (3, 3, 3);
insert into t2 values (5, 5, 5), (2, 2, 2), (4, 4, 4), (3, 3, 3);

table t1;
table t2;

select c1, c2, c3
from t1
where row (c1, c2, c3) IN (select c1, c2, c3 from t2);

/* Creacion de tablas temporales a partir de tablas existentes.
 * 
 * Por ejemplo, de la base de datos world y de la tabla country crear 
 * una tabla temporal */

use world;

drop table if exists t3;

create temporary table t3 
select Name, Continent, Region, SurfaceArea, IndepYear, Population
from country;

table t3;












/* Ejercicio # 1 del Martes 24 de Noviembre */

/* 1- Crear una tabla temporal t4 con los campos Code, Name Continent, Region, 
  SurfaceArea, IndepYear, Population. Hacer que el campo Code sea (PK) Primary Key */

/* Paso 1- Comprobar si la tabla t4 existe y eliminarla si es asi*/

use world; 

drop table if exists t4;
 
/* Paso 2- Crear tabla t4 temporal */ 

create temporary table t4
select Code, Name, Continent, Region, SurfaceArea, IndepYear, Population 
from country;

table t4;
describe t4;   -- La tabla t4 no tiene PK ¿Como lo se ?


alter table t4 add primary key (Code); -- Se crea base de datos y se crea PK


 /* 2- Crear una tabla temporal t5 a partir de la tabla countrylanguage */

drop table if exists t5;

create temporary table t5
select * 
from countrylanguage;

describe t5; -- para ver si la tabla tiene PK

table t5;

/* Nota: Previamente, crear una tabla temporal t6 con los paises que tengan 
 * menos de 4 lenguas oficiales */
-- Nota: Crear tabla temporal t6 con los países que tengan menos de 4 lenguas oficiales

DROP TABLE IF EXISTS t6;

CREATE TEMPORARY TABLE t6
SELECT Code AS CountryCode
FROM t4
WHERE Code NOT IN (
    SELECT CountryCode
    FROM t5
    WHERE IsOfficial = 'T'
    GROUP BY CountryCode
    HAVING COUNT(*) >= 4
);

create temporary table t6    -- resolucion de profe
select co.Code, count(cl.Language) as `Total idiomas`
from country as co left join countrylanguage as cl on co.Code = cl.CountryCode
and cl.IsOfficial = 'T' 
group by co.Code
having `Total idiomas` < 4 
order by `Total idiomas` desc;

TABLE t6;




/* 3- Eliminar de la tabla t4 los paises que tengan menos de 4 lenguas oficiales 
 *  No olvidar hacer la operacion de borrado en el marco de una transaccion */

/* Paso 1: Primero descubrimos qué países tienen 4 o más lenguas oficiales
Si haces esta consulta sobre t5 (o countrylanguage), verás qué códigos de país cumplen tener 4 o más idiomas oficiales: */

SELECT CountryCode
FROM t5
WHERE IsOfficial = 'T'
GROUP BY CountryCode
HAVING COUNT(*) >= 4;


/* Paso 2: La solución completa del punto 3
Unimos ese filtro con tu sentencia DELETE FROM t4 usando NOT IN ("no esté en la lista de los que tienen 4 o más"): */


delete from t4 
where Code not in (
  select CountryCode
  from t5
  where IsOfficial = 'T'
  group by CountryCode 
  having count(*) >= 4
  );


start transaction ;       -- resolucion del profe
delete t4
from t4 join t6 as dt on t4.Code = dt.Code;

-- commit;
-- rollback;
/* Paso 3: Comprueba el resultado */

TABLE t4;
















table country;
table countrylanguage;














