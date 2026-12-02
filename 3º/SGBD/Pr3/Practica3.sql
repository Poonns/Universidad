--Ej1
--1.1
--una vez insertadas las tablas insertamos el departamente y deshacemos la operacion
insert into DEPT (DEPTNO, DNAME, LOC)
values (50, 'HHRR', 'LOS ANGELES');

select * from DEPT where DEPTNO = 50;
rollback;

--1.2
insert into DEPT (DEPTNO, DNAME, LOC)
values (50, 'HHRR', 'LOS ANGELES');

--confirmamos la transaccion y comprobamos cambios en la conexion B
commit;
										select * from DEPT where DEPTNO = 50;
										--DEPTNO	DNAME	LOC
										--50	HHRR	LOS ANGELES

--1.3
--insertamos un empleado
insert into EMP (EMPNO, ENAME, JOB)
values (8001, 'JULIAN', 'CONSULTANT');

select * from EMP where EMPNO = 8001;
--EPNO	ENAME	JOB	MGR	HIREDATE	DEPTNO
--8001	JULIAN	CONSULTANT	(null)	(null)	(null)

--actualizamos los datos de Julian
update EMP
set MGR = 7839,
    HIREDATE = TO_DATE('20/10/83', 'DD/MM/RR'),
    SAL = 3500,
    COMM = 0,
    DEPTNO = 50
where EMPNO = 8001;

select * from EMP where EMPNO = 8001;
--EPNO	ENAME	JOB	MGR	HIREDATE	SAL	COMM	DEPTNO
--8001	JULIAN	CONSULTANT	7839	20/10/83	3500	0	50

--creamos el savepoint 
savepoint SP1;

--volvemos a modificar los datos de Julian
update EMP
set MGR = 7369,
    HIREDATE = TO_DATE('20/10/83', 'DD/MM/RR'),
    SAL = 3500,
    COMM = NULL,
    DEPTNO = 40
where EMPNO = 8001;

select * from EMP where EMPNO = 8001;
--EPNO	ENAME	JOB	MGR	HIREDATE	SAL	COMM	DEPTNO
--8001	JULIAN	CONSULTANT	7369	20/10/83	3500	(null)	40

--volvemos al punto de salvaguarda
rollback to SP1;

select * from EMP where EMPNO = 8001;
--EPNO	ENAME	JOB	MGR	HIREDATE	SAL	COMM	DEPTNO
--8001	JULIAN	CONSULTANT	7839	20/10/83	3500	0	50

--confirmamos las transaccion y comprobamos en conexion B
commit;

										select * from EMP where EMPNO = 8001;
										--EPNO	ENAME	JOB	MGR	HIREDATE	SAL	COMM	DEPTNO
										--8001	JULIAN	CONSULTANT	7839	20/10/83	3500	0	50

--Ej2
--2.1
--insertamos el departamento 60
insert into DEPT (DEPTNO, DNAME, LOC)
values (60, 'INFORMATICA', 'VALENCIA');

--creamos el savepoint
savepoint SP1;

--insertamos al empleado 9061y 9062
insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9061, 'CARLOS', 'ANALYST', 60);

insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9062, 'ANA', 'CLERK', 60);

--creamos el departamento 70
insert into DEPT (DEPTNO, DNAME, LOC)
values (70, 'MARKETING', 'MADRID');

--creamos el savepoint 2
savepoint SP2;

--insertamos al empleado 9071
insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9071, 'PEDRO', 'MANAGER', 70);

--intentamos insertar un empleado duplicado
insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9071, 'PEDRO', 'MANAGER', 70);
--Informe de error -
--ORA-00001: restricción única (GIISGBD213.PK_EMP) violada

--https://docs.oracle.com/error-help/db/ora-00001/

--More Details :
--https://docs.oracle.com/error-help/db/ora-00001/

--volvemos al savepoint 2
rollback to SP2;

select * from EMP where EMPNO = 9071;
--tabla vacia

--volvemos a insertar al empleado 9071
insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9071, 'PEDRO', 'MANAGER', 70);

--volvemos al savepoint 1
rollback to SP1;

--comprobamos el resultado
select * from DEPT where DEPTNO in (60, 70);
--DEPTNO	DNAME	LOC
--60	INFORMATICA	VALENCIA

--insertamos al empleado 9071 y lo asignamos al epartamento 70
insert into EMP (EMPNO, ENAME, JOB, DEPTNO)
values (9071, 'PEDRO', 'MANAGER', 70);
--Informe de error -
--ORA-02291: restricción de integridad (GIISGBD213.FK_DEPTNO) violada - clave principal no encontrada

--https://docs.oracle.com/error-help/db/ora-02291/

--More Details :
--https://docs.oracle.com/error-help/db/ora-02291/

--validamos transaccion y comprobamos en B
commit;

										select * from DEPT where DEPTNO IN (60, 70);
										--DEPTNO	DNAME	LOC
										--60	INFORMATICA	VALENCIA
										
										select * from EMP where EMPNO in (9061, 9062, 9071);
										--tabla vacia
										
--Ej3
--3.1
--establecemos el nivel de aislamiento en la transaccion A
set TRANSACTION ISOLATION LEVEL READ COMMITTED;

										--establecemos el nivel de aislamiento en la conexion B
										set TRANSACTION ISOLATION LEVEL READ COMMITTED;

--insertamos el departamento 151
insert into DEPT (DEPTNO, DNAME)
values (151, 'ADVERTISING');

										select count(*) from DEPT;
										--6
										
select count(*) from DEPT;
--7
commit;

										select count(*) from DEPT;
										--7
										commit;
										select count(*) from DEPT;
										--7

--repetiremos los pasos para serializable
delete from DEPT where DEPTNO = 151;
commit;

set TRANSACTION ISOLATION LEVEL READ COMMITTED;
										set TRANSACTION ISOLATION LEVEL SERIALIZABLE;
										
insert into DEPT (DEPTNO, DNAME) 
values (151, 'ADVERTISING');
										select count(*) from DEPT;
										--6
							
select count(*) from DEPT;
--7
commit;

										select count(*) from DEPT;
										--6
										commit;
										select count(*) from DEPT;
										--7
--3.2
set TRANSACTION ISOLATION LEVEL READ COMMITTED;

										set TRANSACTION ISOLATION LEVEL READ COMMITTED;
										select * from DEPT where DEPTNO = 151;
										--DEPTNO	DNAME	LOC
										--151	ADVERTISING	(null)

update DEPT set DNAME = 'PUBLICIDAD' WHERE DEPTNO = 151;
commit;

										select * from DEPT where DEPTNO = 151;
										--DEPTNO	DNAME	LOC
										--151	PUBLICIDAD	(null)
										commit;
										select * from dept where deptno = 151;
										--DEPTNO	DNAME	LOC
										--151	PUBLICIDAD	(null)
										
update DEPT set DNAME = 'ADVERTISING' where DEPTNO = 151;
commit;

--realizamos las mismas operaciones pero ahora serializable
set TRANSACTION ISOLATION LEVEL READ COMMITTED;

										set TRANSACTION ISOLATION LEVEL SERIALIZABLE;
										select * from DEPT where DEPTNO = 151;
										--DEPTNO	DNAME	LOC
										--151	ADVERTISING	(null)

update DEPT set DNAME = 'PUBLICIDAD' WHERE DEPTNO = 151;
commit;

										select * from DEPT where DEPTNO = 151;
										--DEPTNO	DNAME	LOC
										--151	ADVERTISING	(null)
										commit;
										select * from dept where deptno = 151;
										--DEPTNO	DNAME	LOC
										--151	PUBLICIDAD	(null)
										
update DEPT set DNAME = 'ADVERTISING' where DEPTNO = 151;
commit;

--Ej4
--4.1
set TRANSACTION ISOLATION LEVEL READ COMMITTED;

insert into DEPT (DEPTNO, DNAME)
values (101, 'PRIVACY');

commit;
										set TRANSACTION ISOLATION LEVEL READ COMMITTED;

update DEPT
set DEPTNO = 102
where DEPTNO = 101;

										update DEPT
										set DEPTNO = DEPTNO + 5
										where DEPTNO = 101;
										--(bloqueo hasta que A haga commit)

commit;
										--transaccion terminada: 0 filas actualizadas.
										update DEPT
										set DEPTNO = DEPTNO + 5
										where DEPTNO = 102;
										--1 filas actualizadas.
										
										commit;
										
										select * from DEPT
										where DEPTNO in (101, 102, 107);
										--DPTNO	DNAME
										--107	PRIVACY
										
--4.2
set TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
										set TRANSACTION ISOLATION LEVEL READ COMMITTED;
--bloqueamos las filas para que otras transacciones las modifiquen
select * from DEPT
where DEPTNO >= 100
for update;
--DEPTNO	DNAME	LOC
--107	PRIVACY	(null)
--151	ADVERTISING	(null)
										select count(*) from DEPT
										where DEPTNO < 100;
										--6
--modificamos departamenteos										
update DEPT
set DEPTNO = DEPTNO - 10
where DEPTNO > 100;

select count(*)
from DEPT
where DEPTNO < 100;
--7
--A resta 10 a los identificadores superiores a 100 y puede ver inmediatamente sus propias modificaciones
										select count(*) from DEPT
										where DEPTNO < 100;
										--6
commit;
										commit;
										
										select * from DEPT
										order by DEPTNO;
										--DEPTNO	DNAME	LOC
										--10	ACCOUNTING	NEW YORK
										--20	RESEARCH	DALLAS
										--30	SALES	CHICAGO
										--40	OPERATIONS	BOSTON
										--50	HHRR	LOS ANGELES
										--60	INFORMATICA	VALENCIA
										--97	PRIVACY	(null)
										--141	ADVERTISING	(null)


--4.3
set TRANSACTION ISOLATION LEVEL READ COMMITTED;

										set TRANSACTION ISOLATION LEVEL READ COMMITTED;

--creamos los departamentos
insert into DEPT (DEPTNO, DNAME)
values (110, 'DEPARTAMENTO_A');
commit;

										insert into DEPT (DEPTNO, DNAME)
										values (120, 'DEPARTAMENTO_B');
										commit;

--bloqueamos un departamento en cada conexion
select * from DEPT
where DEPTNO = 110
for update;

										select * from DEPT
										where DEPTNO = 120
										for update;

--modificamos los departamentos bloqueados
update DEPT
set DNAME = 'MODIFICADO_A'
where DEPTNO = 110;

										update DEPT
										set DNAME = 'MODIFICADO_B'
										where DEPTNO = 120;

--A intenta bloquear el departamento de B
select * from DEPT
where DEPTNO = 120
for update;

--A queda esperando

										--B intenta bloquear el de A
										select * from DEPT
										where DEPTNO = 110
										for update;

--se produce un deadlock
--ORA-00060 en A
--Oracle cancela el SELECT de A
--B sigue esperando

--deshacemos la transaccion de A
rollback;

--se libera el departamento 110
--se deshace MODIFICADO_A

										--el SELECT pendiente de B termina
										--B obtiene el bloqueo sobre 110

										--modificamos el departamento 110
										update DEPT
										set DNAME = 'MODIFICADO_POR_B'
										where DEPTNO = 110;

										--guardamos los cambios de B
										     commit;

--comprobamos el resultado
select DEPTNO, DNAME
from DEPT
where DEPTNO IN (110, 120)
order by DEPTNO;

--RESULTADO ESPERADO
--110  MODIFICADO_POR_B
--120  MODIFICADO_B

--DEPTNO	DNAME
--110	MODIFICADO_POR_B
--120	MODIFICADO_B

--Ej5
--5.1
--bloqueamos toda la tabla
lock table DEPT IN SHARE MODE;

										--B puede consultar la tabla
										select * from DEPT;
										--DEPTNO	DNAME	LOC
										--120	MODIFICADO_B	
										--97	PRIVACY	
										--141	ADVERTISING	
										--110	MODIFICADO_POR_B	
										--10	ACCOUNTING	NEW YORK
										--20	RESEARCH	DALLAS
										--30	SALES	CHICAGO
										--40	OPERATIONS	BOSTON
										--50	HHRR	LOS ANGELES
										--60	INFORMATICA	VALENCIA

										--intentamos modificar un registro
										update DEPT
										set DNAME = 'PRUEBA_B'
										where DEPTNO = 50;
										--B queda bloqueada porq A tiene un bloqueo SHARE

select * from DEPT;
--DEPTNO	DNAME	LOC
--120	MODIFICADO_B	
--97	PRIVACY	
--141	ADVERTISING	
--110	MODIFICADO_POR_B	
--10	ACCOUNTING	NEW YORK
--20	RESEARCH	DALLAS
--30	SALES	CHICAGO
--40	OPERATIONS	BOSTON
--50	HHRR	LOS ANGELES
--60	INFORMATICA	VALENCIA

commit;

										--el update de B termina
										--1 fila actualizada

										--deshacemos el cambio de B
										rollback;

-- Comprobamos que el nombre originalse mantiene
select * from DEPT
where DEPTNO = 50;
--DEPTNO	DNAME	LOC
--50	HHRR	LOS ANGELES

--5.2
--bloqueamos toda la tabla
c

										-- B puede leer los registros
										select * from DEPT;
										--DEPTNO	DNAME
										--151	PUBLICIDAD	
										
										update DEPT
										set DNAME = 'PRUEBA_B'
										where DEPTNO = 50;

										-- B queda bloqueada porque A tiene un bloqueo EXCLUSIVE

commit;

										-- el update de B termina
										--1 fila actualizada

										--deshacemos la modificación
										rollback;

select * from DEPT
where DEPTNO = 50;
--DEPTNO	DNAME	LOC
--50  	HHRR  	LOS ANGELES

--5.3
lock table DEPT IN SHARE MODE;
                                       
                                       select * from DEPT
                                       where DEPTNO = 50;
			--DEPTNO 	DNAME	LOC
			--50	HHRR	LOS ANGELES

                                       --intentamos bloquear la fila
                                       select * from DEPT
                                       where DEPTNO = 50
                                       for update;
			--DEPTNO 	DNAME	LOC
			--50	HHRR	LOS ANGELES

                                       -- B queda bloqueada  ya que no puede adquirir el bloqueo mientras A mantiene SHARE


commit;

                                       --el SELECT FOR UPDATE terminay B obtiene el bloqueo de la fila
                                       --liberamos el bloqueo de B
                                       commit;


select * from DEPT
where DEPTNO = 50;
--DEPTNO 	DNAME	LOC
--50	HHRR	LOS ANGELES

--5.4
--bloqueamos DEPT en modo ROW SHARE
LOCK TABLE DEPT IN ROW SHARE MODE;

										--bloqueamos DEPT en modo ROW EXCLUSIVE
										lock table DEPT IN ROW EXCLUSIVE MODE;
										--ambos bloqueos son compatibles, ninguna conexión debe esperar

-- Consultamos los bloqueos activos
select
    SESSION_ID,
    OBJECT_ID,
    LOCKED_MODE
from V$LOCKED_OBJECT
where OBJECT_ID = (
    select OBJECT_ID
    from USER_OBJECTS
    where OBJECT_NAME = 'DEPT'
      AND OBJECT_TYPE = 'TABLE'
);

--SESSION_ID	OBJECT_ID	LOCKED_MODE
--969	916103	2
--1575	916103	3

commit;

										commit;

-- Comprobamos que se han liberado
select SESSION_ID, OBJECT_ID, LOCKED_MODE
from V$LOCKED_OBJECT
where OBJECT_ID = (
    select OBJECT_ID
    from USER_OBJECTS
    where OBJECT_NAME = 'DEPT'
      AND OBJECT_TYPE = 'TABLE'
);
--0 filas

--Ej6
--creamos la tabla EMPGRADE
create table EMPGRADE (
    EMPNO NUMBER(4) PRIMARY KEY,
    GRADE NUMBER,
    constraint FK_EMPGRADE_EMP
        foreign key (EMPNO)
        references EMP(EMPNO)
);

--comprobamos la estructura
desc EMPGRADE;


--asignamos el grado salarial a cada empleado
insert into EMPGRADE (EMPNO, GRADE)
select E.EMPNO,
       NVL((SELECT S.GRADE FROM SALGRADE S WHERE E.SAL BETWEEN S.LOSAL AND S.HISAL), 0)
FROM EMP E;

commit;

--comprobamos el resultado
select E.EMPNO, E.ENAME, E.SAL, G.GRADE
from EMP E
join EMPGRADE G on E.EMPNO = G.EMPNO
order by E.EMPNO;

--7369	SMITH	800	1
--7499	ALLEN	1600	3
--7521	WARD	1250	2
--7566	JONES	2975	4
--7654	MARTIN	1250	2
--7698	BLAKE	2850	4
--7782	CLARK	2450	4
--7788	SCOTT	3000	4
--7839	KING	5000	5
--7844	TURNER	1500	3
--7876	ADAMS	1100	1
--7900	JAMES	950	1
--7902	FORD	3000	4
--7934	MILLER	1300	2
--8001	JULIAN	3500	5



create or replace procedure CREAR_CAGE as

    v_sal_jefe EMP.SAL%TYPE;
    v_sal_emp EMP.SAL%TYPE;
    v_grado EMPGRADE.GRADE%TYPE;
    v_grado_correcto EMPGRADE.GRADE%TYPE;

begin

    --creamos a CAGE
    insert into EMP (EMPNO, ENAME, JOB)
    values (8010, 'CAGE', 'ASSISTANT');

    --guardamos el savepoint1
    savepoint SP1;

    --actualizamos CAGE
    update EMP
    set MGR = 8001,
        HIREDATE = to_date('13/01/83', 'DD/MM/RR'),
        SAL = 3800,
        COMM = 100,
        DEPTNO = 50
    where EMPNO = 8010;

    --obtenemos el salario del jefe
    select SAL into v_sal_jefe
    from EMP
    where EMPNO = 8001;

    --obtenemos el salario de CAGE
    select SAL into v_sal_emp
    from EMP
    where EMPNO = 8010;

    --comprobamos si CAGE cobra menos que su jefe
    if v_sal_emp >= v_sal_jefe then

        --deshacemos la actualizacion
        rollback to SP1;

        --actualizamos con 800 menos que su jefe
        update EMP
        set MGR = 8001,
            HIREDATE = to_date('13/01/83', 'DD/MM/RR'),
            SAL = v_sal_jefe - 800,
            COMM = 100,
            DEPTNO = 50
        where EMPNO = 8010;

    end if;

    --guardamos el savepoint2
    savepoint SP2;

    --asignamos el grado 4 a CAGE
    insert into EMPGRADE (EMPNO, GRADE)
    values (8010, 4);

    --obtenemos el salario definitivo de CAGE
    select SAL into v_sal_emp
    from EMP
    where EMPNO = 8010;

    --obtenemos el grado asignado
    select GRADE into v_grado
    from EMPGRADE
    where EMPNO = 8010;

    --calculamos el grado que corresponde a su salario
    select NVL(
        (select GRADE
         from SALGRADE
         where v_sal_emp between LOSAL and HISAL),
        0
    )
    into v_grado_correcto
    from DUAL;

    --comprobamos si el grado asignado es correcto
    if v_grado <> v_grado_correcto then

        --deshacemos la insercion del grado
        rollback to SP2;

        --insertamos el grado correcto
        insert into EMPGRADE (EMPNO, GRADE)
        values (8010, v_grado_correcto);

    end if;

    --guardamos todos los cambios
    commit;

end;
/

--ejecutamos el procedimiento
begin
    CREAR_CAGE;
end;
/

--comprobamos el resultado
select E.EMPNO, E.ENAME, E.JOB, E.MGR,
       E.HIREDATE, E.SAL, E.COMM,
       E.DEPTNO, G.GRADE
from EMP E
join EMPGRADE G on E.EMPNO = G.EMPNO
where E.EMPNO = 8010;
--EMPNO	ENAME	JOB	MGR	HIREDATE	SAL	COMM	DEPTNO	GRADE
--8010	CAGE	ASSISTANT	8001	13/01/83	2700	100	50	4
