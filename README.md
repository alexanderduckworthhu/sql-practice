# SQL Practice Labs

Oracle-style SQL and PL/SQL exercises using the classic SCOTT `EMP` / `DEPT` schema, plus the MySQL `classicmodels` sample database.

## Files

| File | Topic |
|------|--------|
| `dept_Emp.sql` | Schema, seed data, SELECT / WHERE / aggregates / GROUP BY / subqueries / joins |
| `uni.sql` | PL/SQL procedures — parameters, OUT / IN OUT, SELECT INTO, exceptions |
| `classicmodels.sql` | Classic Models sample DB (MySQL) for extra join practice |

## Suggested order

1. Run `dept_Emp.sql` sections 1–2 to create and load `dept`, `emp`, `salgrade`.
2. Work through query drills in sections 3–10.
3. Run `uni.sql` with `SET SERVEROUTPUT ON` (requires the EMP/DEPT tables).
4. Optionally load `classicmodels.sql` in MySQL for a larger schema.

## Notes

- Dialects: `dept_Emp.sql` and `uni.sql` target Oracle (SQL\*Plus / SQL Developer / Live SQL).
- `classicmodels.sql` targets MySQL.
