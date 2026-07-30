-- =============================================================================
-- SQL Practice: SCOTT EMP / DEPT Schema
-- Oracle-style lab exercises — schema, seed data, then query drills by topic.
-- Run sections top-to-bottom in SQL*Plus, SQL Developer, or Live SQL.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 0. RESET (optional) — drop if re-running the lab from scratch
-- -----------------------------------------------------------------------------
-- DROP TABLE emp CASCADE CONSTRAINTS;
-- DROP TABLE dept CASCADE CONSTRAINTS;
-- DROP TABLE salgrade CASCADE CONSTRAINTS;

-- -----------------------------------------------------------------------------
-- 1. SCHEMA — departments, employees, salary grades
-- -----------------------------------------------------------------------------
CREATE TABLE dept (
  deptno NUMBER(2, 0),
  dname  VARCHAR2(14),
  loc    VARCHAR2(13),
  CONSTRAINT pk_dept PRIMARY KEY (deptno)
);

CREATE TABLE emp (
  empno    NUMBER(4, 0),
  ename    VARCHAR2(10),
  job      VARCHAR2(9),
  mgr      NUMBER(4, 0),
  hiredate DATE,
  sal      NUMBER(7, 2),
  comm     NUMBER(7, 2),
  deptno   NUMBER(2, 0),
  CONSTRAINT pk_emp PRIMARY KEY (empno),
  CONSTRAINT fk_deptno FOREIGN KEY (deptno) REFERENCES dept (deptno)
);

CREATE TABLE salgrade (
  grade NUMBER,
  losal NUMBER,
  hisal NUMBER
);

-- -----------------------------------------------------------------------------
-- 2. SEED DATA
-- -----------------------------------------------------------------------------
INSERT INTO dept VALUES (10, 'ACCOUNTING', 'NEW YORK');
INSERT INTO dept VALUES (20, 'RESEARCH',   'DALLAS');
INSERT INTO dept VALUES (30, 'SALES',      'CHICAGO');
INSERT INTO dept VALUES (40, 'OPERATIONS', 'BOSTON');

INSERT INTO emp VALUES (
  7839, 'KING', 'PRESIDENT', NULL,
  TO_DATE('17-11-1981', 'dd-mm-yyyy'), 5000, NULL, 10
);
INSERT INTO emp VALUES (
  7698, 'BLAKE', 'MANAGER', 7839,
  TO_DATE('1-5-1981', 'dd-mm-yyyy'), 2850, NULL, 30
);
INSERT INTO emp VALUES (
  7782, 'CLARK', 'MANAGER', 7839,
  TO_DATE('9-6-1981', 'dd-mm-yyyy'), 2450, NULL, 10
);
INSERT INTO emp VALUES (
  7566, 'JONES', 'MANAGER', 7839,
  TO_DATE('2-4-1981', 'dd-mm-yyyy'), 2975, NULL, 20
);
INSERT INTO emp VALUES (
  7788, 'SCOTT', 'ANALYST', 7566,
  TO_DATE('13-JUL-87', 'dd-mm-rr') - 85, 3000, NULL, 20
);
INSERT INTO emp VALUES (
  7902, 'FORD', 'ANALYST', 7566,
  TO_DATE('3-12-1981', 'dd-mm-yyyy'), 3000, NULL, 20
);
INSERT INTO emp VALUES (
  7369, 'SMITH', 'CLERK', 7902,
  TO_DATE('17-12-1980', 'dd-mm-yyyy'), 800, NULL, 20
);
INSERT INTO emp VALUES (
  7499, 'ALLEN', 'SALESMAN', 7698,
  TO_DATE('20-2-1981', 'dd-mm-yyyy'), 1600, 300, 30
);
INSERT INTO emp VALUES (
  7521, 'WARD', 'SALESMAN', 7698,
  TO_DATE('22-2-1981', 'dd-mm-yyyy'), 1250, 500, 30
);
INSERT INTO emp VALUES (
  7654, 'MARTIN', 'SALESMAN', 7698,
  TO_DATE('28-9-1981', 'dd-mm-yyyy'), 1250, 1400, 30
);
INSERT INTO emp VALUES (
  7844, 'TURNER', 'SALESMAN', 7698,
  TO_DATE('8-9-1981', 'dd-mm-yyyy'), 1500, 0, 30
);
INSERT INTO emp VALUES (
  7876, 'ADAMS', 'CLERK', 7788,
  TO_DATE('13-JUL-87', 'dd-mm-rr') - 51, 1100, NULL, 20
);
INSERT INTO emp VALUES (
  7900, 'JAMES', 'CLERK', 7698,
  TO_DATE('3-12-1981', 'dd-mm-yyyy'), 950, NULL, 30
);
INSERT INTO emp VALUES (
  7934, 'MILLER', 'CLERK', 7782,
  TO_DATE('23-1-1982', 'dd-mm-yyyy'), 1300, NULL, 10
);

INSERT INTO salgrade VALUES (1, 700, 1200);
INSERT INTO salgrade VALUES (2, 1201, 1400);
INSERT INTO salgrade VALUES (3, 1401, 2000);
INSERT INTO salgrade VALUES (4, 2001, 3000);
INSERT INTO salgrade VALUES (5, 3001, 9999);

COMMIT;

-- -----------------------------------------------------------------------------
-- 3. BASIC SELECT — inspect tables and computed columns
-- Practice: projection, arithmetic expressions
-- -----------------------------------------------------------------------------
SELECT * FROM emp;
SELECT * FROM dept;

SELECT ename, sal, 12 * (sal + 100) AS annual_plus_bonus FROM emp;
SELECT ename, job, sal, comm FROM emp;

-- -----------------------------------------------------------------------------
-- 4. FILTERING — WHERE, NULL, BETWEEN, IN, LIKE, AND / NOT
-- Practice: predicates and pattern matching
-- -----------------------------------------------------------------------------
SELECT ename, job, sal, comm FROM emp WHERE comm IS NOT NULL;

SELECT deptno FROM emp;
SELECT DISTINCT deptno FROM emp;

SELECT ename, job, deptno FROM emp WHERE job = 'CLERK';
SELECT ename, job, sal, comm FROM emp WHERE ename = 'SCOTT';
SELECT ename, sal, comm FROM emp WHERE sal <= comm;

SELECT ename, sal FROM emp WHERE sal BETWEEN 1000 AND 1500;
SELECT empno, ename, sal FROM emp WHERE mgr IN (7902, 7566, 7788);
SELECT empno, ename, mgr, deptno FROM emp WHERE ename IN ('FORD', 'ALLEN');

SELECT ename FROM emp WHERE ename LIKE 'S%';
SELECT ename FROM emp WHERE ename LIKE 'A%';
SELECT ename FROM emp WHERE ename LIKE '_L%';
SELECT ename FROM emp WHERE ename LIKE '%T';

SELECT empno, ename, job, sal FROM emp WHERE sal >= 1100 AND job = 'CLERK';
SELECT ename, job FROM emp WHERE job NOT IN ('CLERK', 'MANAGER', 'ANALYST');

-- -----------------------------------------------------------------------------
-- 5. ORDERING
-- Practice: ASC / DESC, positional ORDER BY
-- -----------------------------------------------------------------------------
SELECT ename, job, deptno FROM emp ORDER BY job;
SELECT ename, job, deptno FROM emp ORDER BY job DESC;

-- -----------------------------------------------------------------------------
-- 6. CURSOR LOOP (PL/SQL) — iterate result rows
-- Practice: FOR loop over an implicit cursor
-- -----------------------------------------------------------------------------
SET SERVEROUTPUT ON;

BEGIN
  FOR rec IN (SELECT ename FROM emp) LOOP
    DBMS_OUTPUT.PUT_LINE('Employee Name: ' || rec.ename);
  END LOOP;
END;
/

-- -----------------------------------------------------------------------------
-- 7. AGGREGATES — AVG, MAX, MIN, SUM, COUNT, NVL
-- Practice: group functions on filtered sets
-- -----------------------------------------------------------------------------
SELECT AVG(sal), MAX(sal), MIN(sal), SUM(sal)
FROM emp
WHERE job LIKE 'ANALYST%';

SELECT COUNT(*) FROM emp WHERE deptno = 10;
SELECT COUNT(comm) FROM emp WHERE deptno = 30;

SELECT AVG(comm) FROM emp;
SELECT AVG(NVL(comm, 0)) FROM emp;

-- -----------------------------------------------------------------------------
-- 8. GROUP BY / HAVING
-- Practice: rollups by department and job; filter groups
-- -----------------------------------------------------------------------------
SELECT deptno, AVG(sal) AS avg_sal FROM emp GROUP BY deptno;
SELECT AVG(sal) FROM emp GROUP BY deptno;

SELECT deptno, job, SUM(sal) AS payroll
FROM emp
GROUP BY deptno, job;

SELECT deptno, MAX(sal) AS max_sal
FROM emp
GROUP BY deptno
HAVING MAX(sal) > 2900;

SELECT job, SUM(sal) AS payroll
FROM emp
WHERE job NOT LIKE 'SALES%'
GROUP BY job
HAVING SUM(sal) > 5000
ORDER BY SUM(sal);

SELECT MAX(AVG(sal)) AS max_dept_avg
FROM emp
GROUP BY deptno;

-- -----------------------------------------------------------------------------
-- 9. SUBQUERIES
-- Practice: compare against a scalar subquery
-- -----------------------------------------------------------------------------
SELECT ename
FROM emp
WHERE sal > (SELECT sal FROM emp WHERE empno = 7566);

SELECT ename
FROM emp
WHERE sal > (SELECT sal FROM emp WHERE ename = 'SCOTT');

-- -----------------------------------------------------------------------------
-- 10. JOINS — emp ↔ dept
-- Practice: old-style equijoin and named columns
-- -----------------------------------------------------------------------------
SELECT * FROM emp, dept;

SELECT e.ename, d.dname
FROM emp e, dept d
WHERE e.deptno = d.deptno
  AND e.ename = 'KING';

SELECT e.ename, e.job, e.sal, d.dname, d.loc
FROM emp e
JOIN dept d ON e.deptno = d.deptno
ORDER BY d.dname, e.ename;
