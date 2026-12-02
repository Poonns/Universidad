--Ej1
--1.1
--creamos las tablas (ejecutar crea_tablas.sql)
--Table ACTORES creado.
--Table PELICULAS creado.
--Table ACTUACION creado.

--una vez creadas metemos la informacion en ellas:
insert into actores select * from GIISGBD.ACTORES_DATOS2;
insert into peliculas select * from GIISGBD.PELICULAS_DATOS2;
insert into actuacion select * from GIISGBD.ACTUACION_DATOS2;
commit;

--1.2
--creamos los indices sobre la columna sexo y anyo
create index idx_sexo on actores (sexo);
create index idx_anyo on peliculas (anyo);

--1.3 
--generamos las estadisticas completas de las tablas incluyendo los indices creados
exec dbms_stats.gather_table_stats (ownname => 'GIISGBD213', tabname => 'ACTORES', cascade => true);
exec dbms_stats.gather_table_stats (ownname => 'GIISGBD213',tabname => 'PELICULAS', cascade => true);
exec dbms_stats.gather_table_stats (ownname => 'GIISGBD213', tabname => 'ACTUACION', cascade => true);

--1.4
--consultamos la informacion de las estadisticas
	--a)tablas
	select table_name, num_rows, blocks, avg_row_len 
	from user_tables 
	where table_name in ('ACTORES', 'PELICULAS', 'ACTUACION');
	
	--ACTORES	9146	244	108
	--ACTUACION	12500	244	111
	--PELICULAS	11182	370	210
	
	--b)columnas
	select table_name, column_name, num_distinct, low_value, high_value, num_nulls, avg_col_len, histogram 
	from user_tab_columns 
	where table_name in ('ACTORES', 'PELICULAS', 'ACTUACION');
	
	--ACTORES	OID	9146	C3173202	C33B3C35	0	5	NONE
	--ACTORES	NOM	9146	41616C746F2C20416E75202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020	6C6120507565626C612C204E69C3B161206465202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020	0	101	NONE
	--ACTORES	SEXO	1	4D	4D	0	2	NONE
	--ACTUACION	ACTOR	9146	C3173202	C33B3C35	0	5	NONE
	--ACTUACION	PELI	11182	C3173108	C33B3B54	0	5	NONE
	--ACTUACION	PAPEL	6585	317374204174746F726E657920202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020	C3897661202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020	0	101	NONE
	--PELICULAS	OID	11182	C3173108	C33B3B54	0	5	NONE
	--PELICULAS	TITULO	11014	2431303030206120546F756368646F776E2020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020	C3BF72626F6C2064652045737061C3B1612C20456C20202020202020202020202020202020202020202020202020202020202020202020202020202020202020	0	201	NONE
	--PELICULAS	ANYO	95	80	C21464	0	4	NONE
	
	--c)indices
	select index_name, table_name, blevel, leaf_blocks, distinct_keys, avg_leaf_blocks_per_key, avg_data_blocks_per_key, clustering_factor, num_rows 
	from user_indexes 
	where index_name in ('IDX_SEXO', 'IDX_ANYO');
	
	--IDX_ANYO	PELICULAS	1	24	95	1	88	8450	11182
	--IDX_SEXO	ACTORES	1	17	1	17	143	143	9146

--1.5
--ACTUACION tiene mas filas que ACTORES pero tienen el mismo numero de bloques (oracle reserva el espacio en el disco en bloques fijos)
--En la avg_col de TITULO, PAPEL y NOM ocupan 201 y 101 bytes, en el documento se especificaba que las tablas se creaban usando char(200) y char(100). Lo que indica esto es que aunque tu alguno de esos campos los rellenes con 2 letras, Oracle rellenara el resto con espacios en blanco derochando memoria
--Solo hay 1 num_distc en sexo, esto quiere decir que todos los valores que se han introducido tienen el mismo sexo, por tanto no tiene sentido tener un indice sobre este campos

--1.6
--eliminamos los indices
drop index idx_sexo;
drop index idx_anyo;

--eliminamos las estadisticas
exec dbms_stats.delete_schema_stats (ownname => 'GIISGBD213');

--1.7
--ejecutamos las consultas del apartado 4 y comprobamos
select table_name, num_rows, blocks, avg_row_len 
from user_tables 
where table_name in ('ACTORES', 'PELICULAS', 'ACTUACION');

--ACTORES	(null)	(null)	(null)		
--ACTUACION	(null)	(null)	(null)	
--PELICULAS	(null)	(null)	(null)

select table_name, column_name, num_distinct, low_value, high_value, num_nulls, avg_col_len, histogram 
from user_tab_columns 
where table_name in ('ACTORES', 'PELICULAS', 'ACTUACION');

--ACTORES	OID	(null)	(null)	(null)	(null)	(null)	NONE
--ACTORES	NOM	(null)	(null)	(null)	(null)	(null)	NONE
--ACTORES	SEXO	(null)	(null)	(null)	(null)	(null)	NONE
--ACTUACION	ACTOR	(null)	(null)	(null)	(null)	(null)	NONE
--ACTUACION	PELI	(null)	(null)	(null)	(null)	(null)	NONE
--ACTUACION	PAPEL	(null)	(null)	(null)	(null)	(null)	NONE
--PELICULAS	OID	(null)	(null)	(null)	(null)	(null)	NONE
--PELICULAS	TITULO	(null)	(null)	(null)	(null)	(null)	NONE
--PELICULAS	ANYO	(null)	(null)	(null)	(null)	(null)	NONE

select index_name, table_name, blevel, leaf_blocks, distinct_keys, avg_leaf_blocks_per_key, avg_data_blocks_per_key, clustering_factor, num_rows 
from user_indexes 
where index_name in ('IDX_SEXO', 'IDX_ANYO');

--IDX_ANYO	PELICULAS	(null)	(null)	(null)	(null)	(null)	(null)	(null)
--IDX_SEXO	ACTORES	(null)	(null)	(null)	(null)	(null)	(null)	(null)

--Ej2
--al inicio de cada ejercicio vaciamos las tablas y volvemos a cargar los datos para asegurarnos de que se encuentran ahi
DELETE FROM actuacion;
DELETE FROM peliculas;
DELETE FROM actores;

insert into actores select * from GIISGBD.ACTORES_DATOS2;
insert into peliculas select * from GIISGBD.PELICULAS_DATOS2;
insert into actuacion select * from GIISGBD.ACTUACION_DATOS2;
--2.1
--ejecutamos las consultas 
select *
from peliculas
where anyo > 1992;
--1400 filas recuperadas en 1,164s

select *
from peliculas p, actuacion act
where p.oid = act.peli
and anyo > 1992;
--50 filas recuperadas en 0,111s

select p.*
from actores a, actuacion x, peliculas p
where a.NOM = 'Loy, Myrna'
and a.OID = X.ACTOR
and p.OID = X.PELI;
--11 fils recuperadas en 0,089s

--2.2
--aplicamos el explain plan for (analiza la consulta y calcula el plan de ejecucion) y hacemos el display (dibuja el plan)
explain plan for
select * from peliculas where ANYO > 1992;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |  1979 |   440K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |  1979 |   440K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
---------------------------------------------------
 
--   1 - filter("ANYO">1992)
 
--Note
-----
--   - dynamic statistics used: dynamic sampling (level=2)
--   - SQL plan baseline "SQL_PLAN_37ncmpadunta7d6672d41" used for this statement

explain plan for 
select * from peliculas p, actuacion act where p.OID = act.PELI and ANYO > 1992;
select * from table(dbms_xplan.display);

--Plan hash value: 1777033210
 
-----------------------------------------------------------------------------------------
--| Id  | Operation             | Name          | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT      |               |  2420 |   841K|   204   (0)| 00:00:01 |
--|*  1 |  HASH JOIN            |               |  2420 |   841K|   204   (0)| 00:00:01 |
--|*  2 |   TABLE ACCESS FULL   | PELICULAS     |  1979 |   440K|   102   (0)| 00:00:01 |
--|   3 |   INDEX FAST FULL SCAN| SYS_C00465413 | 12006 |  1500K|   102   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("P"."OID"="ACT"."PELI")
--   2 - filter("ANYO">1992)
 
--Note
-------
--   - dynamic statistics used: dynamic sampling (level=2)
--   - SQL plan baseline "SQL_PLAN_5rbfp05f7uk3m7c4a039a" used for this statement

explain plan for
select p.* from actores a, actuacion x, peliculas p
where a.NOM = 'Loy, Myrna' and a.OID = X.ACTOR and p.OID = X.PELI;
select * from table(dbms_xplan.display);

--Plan hash value: 1023209607
 
------------------------------------------------------------------------------------------------
--| Id  | Operation                    | Name          | Rows  | Bytes | Cost (%CPU)| Time     |
------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT             |               |     9 |  3321 |    80   (0)| 00:00:01 |
--|   1 |  NESTED LOOPS                |               |     9 |  3321 |    80   (0)| 00:00:01 |
--|   2 |   NESTED LOOPS               |               |     9 |  3321 |    80   (0)| 00:00:01 |
--|   3 |    NESTED LOOPS              |               |     9 |  1269 |    71   (0)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL        | ACTORES       |     3 |   345 |    68   (0)| 00:00:01 |
--|*  5 |     INDEX RANGE SCAN         | SYS_C00465413 |     3 |    78 |     1   (0)| 00:00:01 |
--|*  6 |    INDEX UNIQUE SCAN         | SYS_C00465409 |     1 |       |     0   (0)| 00:00:01 |
--|   7 |   TABLE ACCESS BY INDEX ROWID| PELICULAS     |     1 |   228 |     1   (0)| 00:00:01 |
------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   4 - filter("A"."NOM"='Loy, Myrna')
--   5 - access("A"."OID"="X"."ACTOR")
--   6 - access("P"."OID"="X"."PELI")
 
--Note
-------
--   - dynamic statistics used: dynamic sampling (level=2)

	--a)Sí, los números de la columna Rows son inexactos (estima 12.006 actuaciones en lugar de las 12.500 reales) porque Oracle no tiene las estadísticas para calcularlo bien
	
--2.3
--el mensaje significa que al haber borrado las estadísticas, Oracle ha tenido que leer rápidamente unos pocos bloques al azar para intentar estimar los datos a ciegas

--2.4
--creamos las estadisticas de las tablas (igual que antes pero en vez de table ponemos schema para que lo con todas las tablas de golpe)
exec dbms_stats.gather_schema_stats(ownname => user, cascade => true);

--Procedimiento PL/SQL terminado correctamente.
--Explicado.
--Explicado.
-->>Query Run In:Resultado de la Consulta
--Explicado.
-->>Query Run In:Resultado de la Consulta 1
--Procedimiento PL/SQL terminado correctamente.


--2.5
--volvemos a ejecutar las consultas
explain plan for
select * from peliculas where ANYO > 1992;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |  1999 |   409K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |  1999 |   409K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO">1992)
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_37ncmpadunta7d6672d41" used for this statement

explain plan for 
select * from peliculas p, actuacion act where p.OID = act.PELI and ANYO > 1992;
select * from table(dbms_xplan.display);

--Plan hash value: 1777033210
 
-----------------------------------------------------------------------------------------
--| Id  | Operation             | Name          | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT      |               |  2235 |   700K|   186   (0)| 00:00:01 |
--|*  1 |  HASH JOIN            |               |  2235 |   700K|   186   (0)| 00:00:01 |
--|*  2 |   TABLE ACCESS FULL   | PELICULAS     |  1999 |   409K|   102   (0)| 00:00:01 |
--|   3 |   INDEX FAST FULL SCAN| SYS_C00465413 | 12500 |  1354K|    84   (0)| 00:00:01 |
-----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("P"."OID"="ACT"."PELI")
--   2 - filter("ANYO">1992)
 
--Note
-------

explain plan for
select p.* from actores a, actuacion x, peliculas p
where a.NOM = 'Loy, Myrna' and a.OID = X.ACTOR and p.OID = X.PELI;
select * from table(dbms_xplan.display);

--Plan hash value: 1023209607
 
------------------------------------------------------------------------------------------------
--| Id  | Operation                    | Name          | Rows  | Bytes | Cost (%CPU)| Time     |
------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT             |               |     1 |   326 |    70   (0)| 00:00:01 |
--|   1 |  NESTED LOOPS                |               |     1 |   326 |    70   (0)| 00:00:01 |
--|   2 |   NESTED LOOPS               |               |     1 |   326 |    70   (0)| 00:00:01 |
--|   3 |    NESTED LOOPS              |               |     1 |   116 |    69   (0)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL        | ACTORES       |     1 |   106 |    68   (0)| 00:00:01 |
--|*  5 |     INDEX RANGE SCAN         | SYS_C00465413 |     1 |    10 |     1   (0)| 00:00:01 |
--|*  6 |    INDEX UNIQUE SCAN         | SYS_C00465409 |     1 |       |     0   (0)| 00:00:01 |
--|   7 |   TABLE ACCESS BY INDEX ROWID| PELICULAS     |     1 |   210 |     1   (0)| 00:00:01 |
------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   4 - filter("A"."NOM"='Loy, Myrna')
--   5 - access("A"."OID"="X"."ACTOR")
--   6 - access("P"."OID"="X"."PELI")
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_4z5x6suxn6hpc21f1959c" used for this statement
	
	--a)Desaparece el mensaje de muestreo dinámico. Al tener estadísticas reales, las estimaciones de filas se vuelven exactas (muestra las 12.500 actuaciones reales y 1 sola fila para Myrna Loy) y el coste general calculado se reduce

--borramos las estadisticas
exec dbms_stats.delete_schema_stats(ownname => 'GIISGBD213');

--Ej3
DELETE FROM actuacion;
DELETE FROM peliculas;
DELETE FROM actores;

insert into actores select * from GIISGBD.ACTORES_DATOS2;
insert into peliculas select * from GIISGBD.PELICULAS_DATOS2;
insert into actuacion select * from GIISGBD.ACTUACION_DATOS2;
--3.1
explain plan for
select * from peliculas where ANYO=1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |    47 |  9870 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |    47 |  9870 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"=1920)

explain plan for
select * from peliculas where ANYO<1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |   393 | 89604 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |   393 | 89604 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<1920)
 
--Note
-------
--   - dynamic statistics used: dynamic sampling (level=2)

explain plan for
select * from peliculas where ANYO>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 10800 |  2404K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 10800 |  2404K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO">1920)
 
--Note
-------
--   - dynamic statistics used: dynamic sampling (level=2)

explain plan for
select * from peliculas where ANYO<>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 11194 |  2492K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 11194 |  2492K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<>1920)
 
--Note
-------
--   - dynamic statistics used: dynamic sampling (level=2)

--3.2
--creamos las estadisticas y volvemos a obtener el plan de ejecucion
exec dbms_stats.gather_schema_stats(ownname => 'GIISGBD213', cascade => true);



explain plan for
select * from peliculas where ANYO=1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |    47 |  9870 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |    47 |  9870 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--  1 - filter("ANYO"=1920)

explain plan for
select * from peliculas where ANYO<1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |   450 | 94500 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |   450 | 94500 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<1920)

explain plan for
select * from peliculas where ANYO>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 10686 |  2191K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 10686 |  2191K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO">1920)

explain plan for
select * from peliculas where ANYO<>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 11135 |  2283K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 11135 |  2283K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<>1920)

	--a)no, la estructura del plan de ejecucion es la misma, las cuatro consultas siguen haciendo un escaneo completo de la tabla ya que todavía no existe ningun indice sobre la columna anyo 
	
--3.3
--creamos el indice y generamos las estadisticas
create index idx_anyo on PELICULAS(ANYO);
exec dbms_stats.gather_table_stats(ownname => 'GIISGBD213', tabname => 'PELICULAS', cascade => true);

explain plan for
select * from peliculas where ANYO=1920;
select * from table(dbms_xplan.display);

--Plan hash value: 717746877
 
---------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |           |    47 |  9870 |    37   (0)| 00:00:01 |
--|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| PELICULAS |    47 |  9870 |    37   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_ANYO  |    47 |       |     1   (0)| 00:00:01 |
---------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - access("ANYO"=1920)

explain plan for
select * from peliculas where ANYO<1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |   450 | 94500 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |   450 | 94500 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<1920)

explain plan for
select * from peliculas where ANYO>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 10686 |  2191K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 10686 |  2191K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO">1920)

explain plan for
select * from peliculas where ANYO<>1920;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           | 11135 |  2283K|   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS | 11135 |  2283K|   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<>1920)

	--a)El optimizador solo usa el índice en la consulta ANYO=1920 porque recupera un porcentaje muy pequeño de filas, siendo la opción más barata
	
--3.4
--maximo donde usa el indice
explain plan for 
select * from PELICULAS where ANYO < 1914; 
select * from table(dbms_xplan.display);

--Plan hash value: 717746877
 
---------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |           |   129 | 27090 |   100   (0)| 00:00:01 |
--|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| PELICULAS |   129 | 27090 |   100   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_ANYO  |   129 |       |     2   (0)| 00:00:01 |
---------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - access("ANYO"<1914)

--minimo donde usa el acceso directo a la tabla
explain plan for 
select * from PELICULAS where ANYO < 1915;
select * from table(dbms_xplan.display);

--Plan hash value: 2378278331
 
---------------------------------------------------------------------------------
--| Id  | Operation         | Name      | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |           |   186 | 39060 |   102   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| PELICULAS |   186 | 39060 |   102   (0)| 00:00:01 |
---------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("ANYO"<1915)

--3.5
--eliminamos el indice
drop index idx_anyo;

--Ej4
DELETE FROM actuacion;
DELETE FROM peliculas;
DELETE FROM actores;

insert into actores select * from GIISGBD.ACTORES_DATOS1;
insert into peliculas select * from GIISGBD.PELICULAS_DATOS1;
insert into actuacion select * from GIISGBD.ACTUACION_DATOS1;

--4.1
--creamos las estadisticas adecuadas
exec dbms_stats.gather_table_stats(ownname => 'GIISGBD213', tabname => 'ACTORES', cascade => true);

--4.2
--obtenemos el plan de ejecucion
explain plan for
select * from ACTORES where SEXO = 'H';

--Plan hash value: 2765877494
 
-------------------------------------------------------------------------------
--| Id  | Operation         | Name    | Rows  | Bytes | Cost (%CPU)| Time     |
-------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |         |  1172 |   123K|    68   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| ACTORES |  1172 |   123K|    68   (0)| 00:00:01 |
-------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("SEXO"='H')
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_5sagc315vquw0c4135987" used for this statementselect * from table(dbms_xplan.display);

explain plan for
select count(*) from ACTORES where SEXO = 'H';
select * from table(dbms_xplan.display);

--Plan hash value: 3398582430
 
--------------------------------------------------------------------------------
--| Id  | Operation          | Name    | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT   |         |     1 |     2 |    68   (0)| 00:00:01 |
--|   1 |  SORT AGGREGATE    |         |     1 |     2 |            |          |
--|*  2 |   TABLE ACCESS FULL| ACTORES |  1172 |  2344 |    68   (0)| 00:00:01 |
--------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - filter("SEXO"='H')

--4.3
--creamos el indice y las estadisticas
create index idx_sexo on ACTORES(SEXO);
exec dbms_stats.gather_table_stats(ownname => 'GIISGBD213', tabname => 'ACTORES', cascade => true);

--4.4
--volvemos a ejecutar los planes
explain plan for
select * from ACTORES where SEXO = 'H';
select * from table(dbms_xplan.display);

--Plan hash value: 2070918200
 
--------------------------------------------------------------------------------------------------
--| Id  | Operation                           | Name     | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                    |          |  1382 |   145K|    28   (0)| 00:00:01 |
--|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| ACTORES  |  1382 |   145K|    28   (0)| 00:00:01 |
--|*  2 |   INDEX RANGE SCAN                  | IDX_SEXO |  1382 |       |     3   (0)| 00:00:01 |
--------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - access("SEXO"='H')
 
--Note
-------
 --  - SQL plan baseline "SQL_PLAN_5sagc315vquw02a6b4262" used for this statement

explain plan for
select count(*) from ACTORES where SEXO = 'H';
select * from table(dbms_xplan.display);

--Plan hash value: 3805308972
 
--------------------------------------------------------------------------------
--| Id  | Operation         | Name     | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |          |     1 |     2 |     3   (0)| 00:00:01 |
--|   1 |  SORT AGGREGATE   |          |     1 |     2 |            |          |
--|*  2 |   INDEX RANGE SCAN| IDX_SEXO |  1382 |  2764 |     3   (0)| 00:00:01 |
--------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - access("SEXO"='H')


--4.5
--eliminamos el indice y creamos el indice bitmap y las estadisticas adecuadas
drop index idx_sexo;
create BITMAP index idx_sexo on ACTORES(SEXO);
exec dbms_stats.gather_table_stats(ownname => 'GIISGBD213', tabname => 'ACTORES', cascade => true);

--4.6
--ejecutamos de nuevo el plan de ejecucion
explain plan for
select * from ACTORES where SEXO = 'H';
select * from table(dbms_xplan.display);

--Plan hash value: 2765877494
 
-------------------------------------------------------------------------------
--| Id  | Operation         | Name    | Rows  | Bytes | Cost (%CPU)| Time     |
-------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT  |         |  1382 |   145K|    13   (0)| 00:00:01 |
--|*  1 |  TABLE ACCESS FULL| ACTORES |  1382 |   145K|    13   (0)| 00:00:01 |
-------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - filter("SEXO"='H')
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_5sagc315vquw0c4135987" used for this statement

explain plan for
select count(*) from ACTORES where SEXO = 'H';
select * from table(dbms_xplan.display);

--Plan hash value: 2453959698
 
--------------------------------------------------------------------------------------------
--| Id  | Operation                     | Name     | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT              |          |     1 |     2 |     1   (0)| 00:00:01 |
--|   1 |  SORT AGGREGATE               |          |     1 |     2 |            |          |
--|   2 |   BITMAP CONVERSION COUNT     |          |  1382 |  2764 |     1   (0)| 00:00:01 |
--|*  3 |    BITMAP INDEX FAST FULL SCAN| IDX_SEXO |       |       |            |          |
--------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   3 - filter("SEXO"='H')

--4.7
--oracle ahora si utiliza el indice BITMAP porque es la estructura optima para las columnas con muy pocos valores distintos, mientras que el B-Tree resultaba ineficiente ya que recorrer el arbol con muchisimos valores repetidos es mucho mas costoso que leer la tabla entera

--4.8
--eliminamos el indice 
drop index idx_sexo;

--Ej5
--5.1
exec dbms_stats.gather_table_stats(ownname=>'GIISGBD', tabname=>'ACTORES');
--BEGIN dbms_stats.gather_table_stats(ownname=>'GIISGBD', tabname=>'ACTORES'); END;
--*
--ERROR en la línea 1:
--ORA-20000: Unable to analyze TABLE "GIISGBD"."ACTORES", insufficient privileges or does not exist
--ORA-06512: en "SYS.DBMS_STATS", línea 40751
--ORA-06512: en "SYS.DBMS_STATS", línea 40024
--ORA-06512: en "SYS.DBMS_STATS", línea 40183
--ORA-06512: en "SYS.DBMS_STATS", línea 40732
--ORA-06512: en línea 1

--https://docs.oracle.com/error-help/db/ora-20000/

--More Details :
--https://docs.oracle.com/error-help/db/ora-20000/
--https://docs.oracle.com/error-help/db/ora-06512/
--BEGIN dbms_stats.gather_table_stats(ownname=>'GIISGBD', tabname=>'ACTORES'); END;

--error porque no podemos crear estadisticas sobre tablas que no son nuestras

--5.2 
--ejecutamos el plan de ejecucion para cada una de las consultas
explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where exists (
    select * from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=1980 and a.OID=act.ACTOR);
select * from table(dbms_xplan.display);

--Plan hash value: 2277454862
 
-----------------------------------------------------------------------------------------
--| Id  | Operation            | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT     |                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|*  1 |  HASH JOIN RIGHT SEMI|                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|   2 |   VIEW               | VW_SQ_1        | 19203 |   243K|  6530   (1)| 00:00:01 |
--|*  3 |    HASH JOIN         |                | 19203 |   412K|  6530   (1)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL| PELICULAS_BASE |  1869 | 18690 |  1193   (1)| 00:00:01 |
--|   5 |     TABLE ACCESS FULL| ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|   6 |   TABLE ACCESS FULL  | ACTORES_BASE   |   321K|    33M|  1399   (1)| 00:00:01 |
-----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ITEM_1")
--   3 - access("P"."OID"="ACT"."PELI")
--   4 - filter("P"."ANYO"=1980)
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_gx8r9y045r41w5fb64a4b" used for this statement

explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where a.OID in (
    select act.ACTOR_BASE from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=1980);
select * from table(dbms_xplan.display);

--Plan hash value: 2277454862
 
-----------------------------------------------------------------------------------------
--| Id  | Operation            | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT     |                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|*  1 |  HASH JOIN RIGHT SEMI|                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|   2 |   VIEW               | VW_SQ_1        | 19203 |   243K|  6530   (1)| 00:00:01 |
--|*  3 |    HASH JOIN         |                | 19203 |   412K|  6530   (1)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL| PELICULAS_BASE |  1869 | 18690 |  1193   (1)| 00:00:01 |
--|   5 |     TABLE ACCESS FULL| ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|   6 |   TABLE ACCESS FULL  | ACTORES_BASE   |   321K|    33M|  1399   (1)| 00:00:01 |
-----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ITEM_1")
--   3 - access("P"."OID"="ACT"."PELI")
--   4 - filter("P"."ANYO"=1980)
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_gx8r9y045r41w5fb64a4b" used for this statement

explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where a.OID = any (
    select act.ACTOR_BASE from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=1980);
select * from table(dbms_xplan.display);

--Plan hash value: 2277454862
 
-----------------------------------------------------------------------------------------
--| Id  | Operation            | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT     |                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|*  1 |  HASH JOIN RIGHT SEMI|                | 19203 |  2287K|  7930   (1)| 00:00:01 |
--|   2 |   VIEW               | VW_SQ_1        | 19203 |   243K|  6530   (1)| 00:00:01 |
--|*  3 |    HASH JOIN         |                | 19203 |   412K|  6530   (1)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL| PELICULAS_BASE |  1869 | 18690 |  1193   (1)| 00:00:01 |
--|   5 |     TABLE ACCESS FULL| ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|   6 |   TABLE ACCESS FULL  | ACTORES_BASE   |   321K|    33M|  1399   (1)| 00:00:01 |
-----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ITEM_1")
--   3 - access("P"."OID"="ACT"."PELI")
--   4 - filter("P"."ANYO"=1980)
 
--Note
-------
--   - SQL plan baseline "SQL_PLAN_gx8r9y045r41w5fb64a4b" used for this statement

explain plan for
select distinct a.NOM, a.SEXO
from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act, GIISGBD.ACTORES_BASE a
where p.OID = act.PELI and a.OID = act.ACTOR and p.ANYO = 1980;
select * from table(dbms_xplan.display);

--Plan hash value: 1022368436
 
-------------------------------------------------------------------------------------------------
--| Id  | Operation            | Name           | Rows  | Bytes |TempSpc| Cost (%CPU)| Time     |
-------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT     |                | 19053 |  2437K|       |  8491   (1)| 00:00:01 |
--|   1 |  HASH UNIQUE         |                | 19053 |  2437K|  2736K|  8491   (1)| 00:00:01 |
--|*  2 |   HASH JOIN          |                | 19053 |  2437K|       |  7930   (1)| 00:00:01 |
--|*  3 |    HASH JOIN         |                | 19203 |   412K|       |  6530   (1)| 00:00:01 |
--|*  4 |     TABLE ACCESS FULL| PELICULAS_BASE |  1869 | 18690 |       |  1193   (1)| 00:00:01 |
--|   5 |     TABLE ACCESS FULL| ACTUACION_BASE |  1196K|    13M|       |  5334   (1)| 00:00:01 |
--|   6 |    TABLE ACCESS FULL | ACTORES_BASE   |   321K|    33M|       |  1399   (1)| 00:00:01 |
-------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   2 - access("A"."OID"="ACT"."ACTOR")
--   3 - access("P"."OID"="ACT"."PELI")
--   4 - filter("P"."ANYO"=1980)
 
--Note
-------
--   - this is an adaptive plan

	--a) si, el optimizador interpreta las tres primeras consultas (exist, in, any) de manera identica pero algo diferente para el join con el distinct
	  --similitud: las tres primeras consultas tienen el mismo coste y un plan muy similar, oracle detecta que aunque esten escritas de manera distinta logicamente piden lo mismo
	  --diferencia: la otra consulta tiene un coste casi identico porque oracle primero resuelve la reunion y luego tiene que añadir una operacion extra para eliminar los duplicados

--5.3
--cambiamos el valor a 2000 y volvemos a ejecutar los planes
explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where exists (
    select * from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=2000 and a.OID=act.ACTOR);
select * from table(dbms_xplan.display);

--Plan hash value: 246968640
 
-------------------------------------------------------------------------------------------------
--| Id  | Operation                    | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT             |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   1 |  NESTED LOOPS                |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   2 |   NESTED LOOPS               |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   3 |    VIEW                      | VW_SQ_1        |    26 |   338 |  6530   (1)| 00:00:01 |
--|   4 |     HASH UNIQUE              |                |    26 |   572 |            |          |
--|*  5 |      HASH JOIN               |                |    26 |   572 |  6530   (1)| 00:00:01 |
--|*  6 |       TABLE ACCESS FULL      | PELICULAS_BASE |     3 |    30 |  1193   (1)| 00:00:01 |
--|   7 |       TABLE ACCESS FULL      | ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|*  8 |    INDEX UNIQUE SCAN         | SYS_C0013134   |     1 |       |     0   (0)| 00:00:01 |
--|   9 |   TABLE ACCESS BY INDEX ROWID| ACTORES_BASE   |     1 |   109 |     1   (0)| 00:00:01 |
-------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   5 - access("P"."OID"="ACT"."PELI")
--   6 - filter("P"."ANYO"=2000)
--   8 - access("A"."OID"="ITEM_1")
 
--Note
-------
--   - this is an adaptive plan

explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where a.OID in (
    select act.ACTOR from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=2000);
select * from table(dbms_xplan.display);

--Plan hash value: 2413616694
 
-------------------------------------------------------------------------------------------------
--| Id  | Operation                    | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT             |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   1 |  NESTED LOOPS                |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   2 |   NESTED LOOPS               |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   3 |    VIEW                      | VW_NSO_1       |    26 |   338 |  6530   (1)| 00:00:01 |
--|   4 |     HASH UNIQUE              |                |    26 |   572 |            |          |
--|*  5 |      HASH JOIN               |                |    26 |   572 |  6530   (1)| 00:00:01 |
--|*  6 |       TABLE ACCESS FULL      | PELICULAS_BASE |     3 |    30 |  1193   (1)| 00:00:01 |
--|   7 |       TABLE ACCESS FULL      | ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|*  8 |    INDEX UNIQUE SCAN         | SYS_C0013134   |     1 |       |     0   (0)| 00:00:01 |
--|   9 |   TABLE ACCESS BY INDEX ROWID| ACTORES_BASE   |     1 |   109 |     1   (0)| 00:00:01 |
-------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   5 - access("P"."OID"="ACT"."PELI")
--   6 - filter("P"."ANYO"=2000)
--   8 - access("A"."OID"="ACTOR")
 
--Note
-------
--   - this is an adaptive plan

explain plan for
select a.NOM, a.SEXO
from GIISGBD.ACTORES_BASE a
where a.OID = any (
    select act.ACTOR_BASE from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act
    where p.OID=act.PELI and p.ANYO=2000);
select * from table(dbms_xplan.display);

--Plan hash value: 2413616694
 
-------------------------------------------------------------------------------------------------
--| Id  | Operation                    | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
-------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT             |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   1 |  NESTED LOOPS                |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   2 |   NESTED LOOPS               |                |    26 |  3172 |  6557   (1)| 00:00:01 |
--|   3 |    VIEW                      | VW_NSO_1       |    26 |   338 |  6530   (1)| 00:00:01 |
--|   4 |     HASH UNIQUE              |                |    26 |   572 |            |          |
--|*  5 |      HASH JOIN               |                |    26 |   572 |  6530   (1)| 00:00:01 |
--|*  6 |       TABLE ACCESS FULL      | PELICULAS_BASE |     3 |    30 |  1193   (1)| 00:00:01 |
--|   7 |       TABLE ACCESS FULL      | ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|*  8 |    INDEX UNIQUE SCAN         | SYS_C0013134   |     1 |       |     0   (0)| 00:00:01 |
--|   9 |   TABLE ACCESS BY INDEX ROWID| ACTORES_BASE   |     1 |   109 |     1   (0)| 00:00:01 |
-------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   5 - access("P"."OID"="ACT"."PELI")
--   6 - filter("P"."ANYO"=2000)
--   8 - access("A"."OID"="ACTOR")
 
--Note
-------
--   - this is an adaptive plan

explain plan for
select distinct a.NOM, a.SEXO
from GIISGBD.PELICULAS_BASE p, GIISGBD.ACTUACION_BASE act, GIISGBD.ACTORES_BASE a
where p.OID = act.PELI and a.OID = act.ACTOR and p.ANYO = 2000;
select * from table(dbms_xplan.display);

--Plan hash value: 3078391215
 
--------------------------------------------------------------------------------------------------
--| Id  | Operation                     | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT              |                |    25 |  3275 |  6557   (1)| 00:00:01 |
--|   1 |  HASH UNIQUE                  |                |    25 |  3275 |  6557   (1)| 00:00:01 |
--|   2 |   NESTED LOOPS                |                |    25 |  3275 |  6556   (1)| 00:00:01 |
--|   3 |    NESTED LOOPS               |                |    26 |  3275 |  6556   (1)| 00:00:01 |
--|*  4 |     HASH JOIN                 |                |    26 |   572 |  6530   (1)| 00:00:01 |
--|*  5 |      TABLE ACCESS FULL        | PELICULAS_BASE |     3 |    30 |  1193   (1)| 00:00:01 |
--|   6 |      TABLE ACCESS FULL        | ACTUACION_BASE |  1196K|    13M|  5334   (1)| 00:00:01 |
--|*  7 |     INDEX UNIQUE SCAN         | SYS_C0013134   |     1 |       |     0   (0)| 00:00:01 |
--|   8 |    TABLE ACCESS BY INDEX ROWID| ACTORES_BASE   |     1 |   109 |     1   (0)| 00:00:01 |
--------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   4 - access("P"."OID"="ACT"."PELI")
--   5 - filter("P"."ANYO"=2000)
--   7 - access("A"."OID"="ACT"."ACTOR")
 
--Note
-------
--   - this is an adaptive plan

	--a) si hay diferencia, al estimar una unica fila el optimizador cambia de estrategia del cruce final a bucles anidados para aprovechar el indice de ACTORES (indice por pk) reduciendo el coste de 

--Ej6
DELETE FROM actuacion;
DELETE FROM peliculas;
DELETE FROM actores;

insert into actores select * from GIISGBD.ACTORES_DATOS1;
insert into peliculas select * from GIISGBD.PELICULAS_DATOS1;
insert into actuacion select * from GIISGBD.ACTUACION_DATOS1;

create table ACTORES_BASE as select * from GIISGBD.ACTORES_BASE;
create table PELICULAS_BASE as select * from GIISGBD.PELICULAS_BASE;
create table ACTUACION_BASE as select * from GIISGBD.ACTUACION_BASE;

--6.1
--limpiamos las estadisticas anteriores y generamos las nuevas
exec dbms_stats.delete_schema_stats(ownname => 'GIISGBD213');
exec dbms_stats.gather_schema_stats(ownname => 'GIISGBD213', cascade => true);

--6.2
--obtenemos los planes de ejecucion de las consultas
explain plan for
select a.NOM, p.TITULO, act.PAPEL, p.ANYO
from ACTORES a, PELICULAS p, ACTUACION act
where a.OID = act.ACTOR and p.OID = act.PELI and a.SEXO = 'H' and p.TITULO like 'Lost%';
select * from table(dbms_xplan.display);

--Plan hash value: 2628240567
 
--------------------------------------------------------------------------------------------------
--| Id  | Operation                      | Name          | Rows  | Bytes | Cost (%CPU)| Time     |
--------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT               |               |     7 |  3003 |    90   (2)| 00:00:01 |
--|   1 |  NESTED LOOPS                  |               |     7 |  3003 |    90   (2)| 00:00:01 |
--|   2 |   NESTED LOOPS                 |               |    12 |  3003 |    90   (2)| 00:00:01 |
--|   3 |    MERGE JOIN                  |               |    12 |  3852 |    78   (2)| 00:00:01 |
--|*  4 |     TABLE ACCESS BY INDEX ROWID| PELICULAS     |     1 |   210 |     9   (0)| 00:00:01 |
--|   5 |      INDEX FULL SCAN           | SYS_C00465409 |   105 |       |     4   (0)| 00:00:01 |
--|*  6 |     SORT JOIN                  |               |  2500 |   270K|    69   (2)| 00:00:01 |
--|   7 |      TABLE ACCESS FULL         | ACTUACION     |  2500 |   270K|    68   (0)| 00:00:01 |
--|*  8 |    INDEX UNIQUE SCAN           | SYS_C00465405 |     1 |       |     0   (0)| 00:00:01 |
--|*  9 |   TABLE ACCESS BY INDEX ROWID  | ACTORES       |     1 |   108 |     1   (0)| 00:00:01 |
--------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   4 - filter("P"."TITULO" LIKE 'Lost%')
--   6 - access("P"."OID"="ACT"."PELI")
--       filter("P"."OID"="ACT"."PELI")
--   8 - access("A"."OID"="ACT"."ACTOR")
--   9 - filter("A"."SEXO"='H')

explain plan for
select a.NOM, p.TITULO, act.PAPEL, p.ANYO
from ACTORES_BASE a, PELICULAS_BASE p, ACTUACION_BASE act
where a.OID = act.ACTOR and p.OID = act.PELI and a.SEXO = 'H' and p.TITULO like 'Lost%';
select * from table(dbms_xplan.display);

--Plan hash value: 3843852525
 
----------------------------------------------------------------------------------------
--| Id  | Operation           | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT    |                |     1 |   429 |   223   (1)| 00:00:01 |
--|*  1 |  HASH JOIN          |                |     1 |   429 |   223   (1)| 00:00:01 |
--|*  2 |   HASH JOIN         |                |     1 |   321 |   169   (0)| 00:00:01 |
--|*  3 |    TABLE ACCESS FULL| PELICULAS_BASE |     1 |   210 |    98   (0)| 00:00:01 |
--|   4 |    TABLE ACCESS FULL| ACTUACION_BASE | 14964 |  1622K|    71   (0)| 00:00:01 |
--|*  5 |   TABLE ACCESS FULL | ACTORES_BASE   |  5636 |   594K|    53   (0)| 00:00:01 |
----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ACT"."ACTOR")
--   2 - access("P"."OID"="ACT"."PELI")
--   3 - filter("P"."TITULO" LIKE 'Lost%')
--   5 - filter("A"."SEXO"='H')

explain plan for
select a.NOM, p.TITULO, act.PAPEL, p.ANYO
from ACTORES_BASE a, PELICULAS_BASE p, ACTUACION_BASE act
where a.OID = act.ACTOR and p.OID = act.PELI and a.SEXO = 'H' and p.TITULO like '%Empire%';
select * from table(dbms_xplan.display);

--Plan hash value: 3843852525
 
----------------------------------------------------------------------------------------
--| Id  | Operation           | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT    |                |   374 |   156K|   223   (1)| 00:00:01 |
--|*  1 |  HASH JOIN          |                |   374 |   156K|   223   (1)| 00:00:01 |
--|*  2 |   HASH JOIN         |                |   748 |   234K|   169   (0)| 00:00:01 |
--|*  3 |    TABLE ACCESS FULL| PELICULAS_BASE |   563 |   115K|    98   (0)| 00:00:01 |
--|   4 |    TABLE ACCESS FULL| ACTUACION_BASE | 14964 |  1622K|    71   (0)| 00:00:01 |
--|*  5 |   TABLE ACCESS FULL | ACTORES_BASE   |  5636 |   594K|    53   (0)| 00:00:01 |
----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ACT"."ACTOR")
--   2 - access("P"."OID"="ACT"."PELI")
--   3 - filter("P"."TITULO" LIKE '%Empire%')
--   5 - filter("A"."SEXO"='H')

--6.3
--creamos indices en los cruces del join
create index idx_base_act_oid on ACTORES_BASE(OID);
create index idx_base_peli_oid on PELICULAS_BASE(OID);
create index idx_base_actu_actor on ACTUACION_BASE(ACTOR);
create index idx_base_actu_peli on ACTUACION_BASE(PELI);

--creamos indices en las columnas filtradas por el whre
create index idx_base_titulo on PELICULAS_BASE(TITULO);
create bitmap index idx_base_sexo on ACTORES_BASE(SEXO);

-- actualizamos estadisticas de las tablas bases
exec dbms_stats.gather_table_stats(ownname=>'GIISGBD213', tabname=>'ACTORES_BASE', cascade=>true);
exec dbms_stats.gather_table_stats(ownname=>'GIISGBD213', tabname=>'PELICULAS_BASE', cascade=>true);
exec dbms_stats.gather_table_stats(ownname=>'GIISGBD213', tabname=>'ACTUACION_BASE', cascade=>true);

--plan de ejecucion de las consultas
explain plan for
select a.NOM, p.TITULO, act.PAPEL, p.ANYO
from ACTORES_BASE a, PELICULAS_BASE p, ACTUACION_BASE act
where a.OID = act.ACTOR and p.OID = act.PELI and a.SEXO = 'H' and p.TITULO like 'Lost%';
select * from table(dbms_xplan.display);

--Plan hash value: 2959297958
 
---------------------------------------------------------------------------------------------------------------
--| Id  | Operation                              | Name               | Rows  | Bytes | Cost (%CPU)| Time     |
---------------------------------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT                       |                    |     1 |   429 |     9   (0)| 00:00:01 |
--|   1 |  NESTED LOOPS                          |                    |     1 |   429 |     9   (0)| 00:00:01 |
--|   2 |   NESTED LOOPS                         |                    |     1 |   429 |     9   (0)| 00:00:01 |
--|   3 |    NESTED LOOPS                        |                    |     1 |   321 |     7   (0)| 00:00:01 |
--|   4 |     TABLE ACCESS BY INDEX ROWID BATCHED| PELICULAS_BASE     |     1 |   210 |     4   (0)| 00:00:01 |
--|*  5 |      INDEX RANGE SCAN                  | IDX_BASE_TITULO    |     1 |       |     2   (0)| 00:00:01 |
--|   6 |     TABLE ACCESS BY INDEX ROWID BATCHED| ACTUACION_BASE     |     1 |   111 |     3   (0)| 00:00:01 |
--|*  7 |      INDEX RANGE SCAN                  | IDX_BASE_ACTU_PELI |     1 |       |     1   (0)| 00:00:01 |
--|*  8 |    INDEX RANGE SCAN                    | IDX_BASE_ACT_OID   |     1 |       |     1   (0)| 00:00:01 |
--|*  9 |   TABLE ACCESS BY INDEX ROWID          | ACTORES_BASE       |     1 |   108 |     2   (0)| 00:00:01 |
---------------------------------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   5 - access("P"."TITULO" LIKE 'Lost%')
--       filter("P"."TITULO" LIKE 'Lost%')
--   7 - access("P"."OID"="ACT"."PELI")
--   8 - access("A"."OID"="ACT"."ACTOR")
--   9 - filter("A"."SEXO"='H')
 
--Note
-------
--   - this is an adaptive plan

explain plan for
select a.NOM, p.TITULO, act.PAPEL, p.ANYO
from ACTORES_BASE a, PELICULAS_BASE p, ACTUACION_BASE act
where a.OID = act.ACTOR and p.OID = act.PELI and a.SEXO = 'H' and p.TITULO like '%Empire%';
select * from table(dbms_xplan.display);

--Plan hash value: 2991472254
 
----------------------------------------------------------------------------------------
--| Id  | Operation           | Name           | Rows  | Bytes | Cost (%CPU)| Time     |
----------------------------------------------------------------------------------------
--|   0 | SELECT STATEMENT    |                |    92 | 39468 |   223   (1)| 00:00:01 |
--|*  1 |  HASH JOIN          |                |    92 | 39468 |   223   (1)| 00:00:01 |
--|*  2 |   TABLE ACCESS FULL | ACTORES_BASE   |  1382 |   145K|    53   (0)| 00:00:01 |
--|*  3 |   HASH JOIN         |                |   748 |   234K|   169   (0)| 00:00:01 |
--|*  4 |    TABLE ACCESS FULL| PELICULAS_BASE |   563 |   115K|    98   (0)| 00:00:01 |
--|   5 |    TABLE ACCESS FULL| ACTUACION_BASE | 14964 |  1622K|    71   (0)| 00:00:01 |
----------------------------------------------------------------------------------------
 
--Predicate Information (identified by operation id):
-----------------------------------------------------
 
--   1 - access("A"."OID"="ACT"."ACTOR")
--   2 - filter("A"."SEXO"='H')
--   3 - access("P"."OID"="ACT"."PELI")
--   4 - filter("P"."TITULO" LIKE '%Empire%')
 
--Note
-------
--   - this is an adaptive plan

--para la segunda consulta se reduce drasticamente el coste (de 223 a 9) ya que Lost% al empezar por una letra el optimizador encuentra la ruta mas rapida y cruza las tablas eficientemente, mientras que la tercera consulta al tener el filtro de %Empire% el optimizador al no reconocer el caracter % no sabe por donde empezar a buscar en el arbol por tanto hace un escaneo completo

--por ultimo borramos las tablas intermedias
drop table ACTORES_BASE;
drop table PELICULAS_BASE;
drop table ACTUACION_BASE;



