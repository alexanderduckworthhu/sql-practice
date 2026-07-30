-- =============================================================================
-- SQL Practice: PL/SQL Procedures (Oracle)
-- Progressive lab — hello world → parameters → OUT/IN OUT → table lookups
-- Requires: SCOTT EMP/DEPT (see dept_Emp.sql) and SET SERVEROUTPUT ON
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Exercise 1 — Hello World procedure
-- Goal: CREATE OR REPLACE PROCEDURE, EXEC / anonymous call
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE hello IS
BEGIN
  DBMS_OUTPUT.PUT_LINE('Hello World');
END;
/

EXEC hello;

-- -----------------------------------------------------------------------------
-- Exercise 2 — Single IN parameter
-- Goal: pass a value into a procedure and print it
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display (n INT) IS
BEGIN
  DBMS_OUTPUT.PUT_LINE('N is ' || n);
END;
/

EXEC display(10);

-- -----------------------------------------------------------------------------
-- Exercise 3 — Two IN parameters, arithmetic
-- Goal: use multiple parameters in expressions
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE disp_ab (a INT, b INT) IS
BEGIN
  DBMS_OUTPUT.PUT_LINE('A + B is ' || (a + b));
  DBMS_OUTPUT.PUT_LINE('A * B is ' || (a * b));
END;
/

EXEC disp_ab(10, 20);

-- -----------------------------------------------------------------------------
-- Exercise 4 — VARCHAR2 parameter (greeting)
-- Goal: string concatenation with VARCHAR2
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE hi (name VARCHAR2) IS
BEGIN
  DBMS_OUTPUT.PUT_LINE('Hi ' || name || '!');
END;
/

EXEC hi('Somchai');

-- -----------------------------------------------------------------------------
-- Exercise 5 — OUT parameter
-- Goal: return a result via OUT; capture it in an anonymous block
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sum_ab (a INT, b INT, c OUT INT) IS
BEGIN
  c := a + b;
END;
/

DECLARE
  r INT;
BEGIN
  sum_ab(23, 29, r);
  DBMS_OUTPUT.PUT_LINE('Sum is ' || r);
END;
/

-- -----------------------------------------------------------------------------
-- Exercise 6 — IN OUT parameter
-- Goal: read and write the same parameter; observe side effects outside
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE inout_c (a INT, b IN OUT INT) IS
BEGIN
  b := a + b;
  DBMS_OUTPUT.PUT_LINE('Sum is ' || b);
END;
/

DECLARE
  val_a INT := 5;
  val_b INT := 10;
BEGIN
  inout_c(val_a, val_b);
  DBMS_OUTPUT.PUT_LINE('The new value of val_b outside the procedure is: ' || val_b);
END;
/

-- -----------------------------------------------------------------------------
-- Exercise 7 — SELECT INTO with %TYPE (EMP lookup by name)
-- Goal: anchored types, SELECT INTO, NO_DATA_FOUND exception
-- Prerequisite: EMP table from dept_Emp.sql
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE employee IS
  ena emp.ename%TYPE;
  esa emp.sal%TYPE;
BEGIN
  SELECT ename, sal
  INTO ena, esa
  FROM emp
  WHERE ename = 'KING';

  DBMS_OUTPUT.PUT_LINE('NAME: ' || ena);
  DBMS_OUTPUT.PUT_LINE('SALARY: ' || esa);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Employee does not exist');
END;
/

EXEC employee;

-- -----------------------------------------------------------------------------
-- Exercise 8 — Same lookup with explicit VARCHAR2 / NUMBER types
-- Goal: compare %TYPE vs hardcoded declarations
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE employee1 IS
  ena VARCHAR2(10);
  esa NUMBER(7, 2);
BEGIN
  SELECT ename, sal
  INTO ena, esa
  FROM emp
  WHERE ename = 'SCOTT';

  DBMS_OUTPUT.PUT_LINE('Name: ' || ena);
  DBMS_OUTPUT.PUT_LINE('Salary: ' || esa);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Employee does not exist');
END;
/

EXEC employee1;

-- -----------------------------------------------------------------------------
-- Exercise 9 — Department lookup with IN + OUT parameters
-- Goal: map a deptno to dname/loc via OUT args
-- Prerequisite: DEPT table from dept_Emp.sql
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE deptshow (
  v_deptno IN  NUMBER,
  v_dname  OUT VARCHAR2,
  v_loc    OUT VARCHAR2
) AS
BEGIN
  SELECT dname, loc
  INTO v_dname, v_loc
  FROM dept
  WHERE deptno = v_deptno;

  DBMS_OUTPUT.PUT_LINE('Department Name: ' || v_dname);
  DBMS_OUTPUT.PUT_LINE('Location: ' || v_loc);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('No data found');
END;
/

DECLARE
  v_dname VARCHAR2(50);
  v_loc   VARCHAR2(50);
BEGIN
  deptshow(10, v_dname, v_loc);
END;
/

-- -----------------------------------------------------------------------------
-- Exercise 10 — Department lookup with locals only (IN parameter)
-- Goal: %TYPE locals instead of OUT parameters
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE deptshow2 (v_deptno IN NUMBER) AS
  v_dname dept.dname%TYPE;
  v_loc   dept.loc%TYPE;
BEGIN
  SELECT dname, loc
  INTO v_dname, v_loc
  FROM dept
  WHERE deptno = v_deptno;

  DBMS_OUTPUT.PUT_LINE('Department Name: ' || v_dname);
  DBMS_OUTPUT.PUT_LINE('Location: ' || v_loc);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('No data found');
END;
/

EXEC deptshow2(10);

-- -----------------------------------------------------------------------------
-- Exercise 11 — Join EMP + DEPT by employee name
-- Goal: multi-table SELECT INTO; print a full employee profile
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE dept_empshow (v_name IN VARCHAR2) AS
  v_ename emp.ename%TYPE;
  v_job   emp.job%TYPE;
  v_sal   emp.sal%TYPE;
  v_dname dept.dname%TYPE;
  v_loc   dept.loc%TYPE;
BEGIN
  SELECT e.ename, e.job, e.sal, d.dname, d.loc
  INTO v_ename, v_job, v_sal, v_dname, v_loc
  FROM emp e, dept d
  WHERE e.deptno = d.deptno
    AND e.ename = v_name;

  DBMS_OUTPUT.PUT_LINE('Employee Name: ' || v_ename);
  DBMS_OUTPUT.PUT_LINE('Employee Job: ' || v_job);
  DBMS_OUTPUT.PUT_LINE('Employee Salary: ' || v_sal);
  DBMS_OUTPUT.PUT_LINE('Department Name: ' || v_dname);
  DBMS_OUTPUT.PUT_LINE('Location: ' || v_loc);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('No data found');
END;
/

EXEC dept_empshow('KING');
EXEC dept_empshow('SCOTT');
