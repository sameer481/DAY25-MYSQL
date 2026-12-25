# Day 25 — MySQL Subqueries

A **subquery** (also known as an **inner query** or **nested query**) is a SQL query nested inside another SQL query (the **outer query**). Subqueries are enclosed in parentheses `()` and are used to return data that will be used by the main query as a condition, a derived table, or a computed value.

---

## 1. Basic Syntax

```sql
SELECT column_name(s)
FROM table_name
WHERE column_name operator (
    SELECT column_name
    FROM another_table
    WHERE condition
);
```

### How It Executes
- **Non-correlated subquery**: The inner query runs **once** first, and its result is passed to the outer query.
- **Correlated subquery**: The inner query depends on values from the outer query and executes **once per row** processed by the outer query.

---

## 2. Types of Subqueries

### A. By Return Shape
1. **Scalar Subquery**: Returns a single value (1 row, 1 column). Can be used anywhere a single expression is valid (`SELECT`, `WHERE`, `HAVING`, `SET`).
2. **Single-Row Subquery**: Returns at most 1 row. Used with single-row comparison operators: `=`, `!=`, `<>`, `>`, `<`, `>=`, `<=`.
3. **Multi-Row Subquery**: Returns multiple rows (1 column). Used with multi-row operators: `IN`, `NOT IN`, `ANY` / `SOME`, `ALL`.
4. **Multi-Column Subquery**: Returns multiple columns. Used for tuple comparisons, e.g., `WHERE (col1, col2) IN (SELECT a, b FROM ...)`.
5. **Table Subquery (Derived Table)**: Returns a full result set (multiple rows and columns), used in the `FROM` or `JOIN` clause with an alias.

### B. By Dependency
1. **Non-Correlated Subquery**: Independent of the outer query. Can be executed standalone.
2. **Correlated Subquery**: References one or more columns from the outer query. Cannot be executed standalone.

---

## 3. Where Subqueries Can Be Used

| Clause | Purpose |
| :--- | :--- |
| `WHERE` | Filter rows based on dynamic values or sets |
| `HAVING` | Filter grouped results using aggregated comparisons |
| `SELECT` | Compute a scalar value per row |
| `FROM` | Create a derived (temporary) table for further querying |
| `INSERT` | Insert rows selected from another table |
| `UPDATE` | Update rows based on values from another query |
| `DELETE` | Delete rows matching a condition from another query |

---

## 4. Key Operators for Subqueries

- **`IN` / `NOT IN`**: Checks if a value matches any value in the subquery result.
  > **Note**: If a `NOT IN` subquery returns any `NULL` value, the entire `NOT IN` condition evaluates to `UNKNOWN` (no rows returned). Prefer `NOT EXISTS` when `NULL`s are possible.
- **`ANY` / `SOME`**: Returns `TRUE` if the comparison is true for **at least one** value in the subquery result (e.g., `> ANY (...)` means greater than the minimum).
- **`ALL`**: Returns `TRUE` if the comparison is true for **every** value in the subquery result (e.g., `> ALL (...)` means greater than the maximum).
- **`EXISTS` / `NOT EXISTS`**: Checks whether the subquery returns at least one row. Stops scanning as soon as a match is found, making it efficient for large datasets.

---

## 5. Subqueries vs. JOINs

- **Subqueries** are often easier to read for step-by-step logic, filtering with `EXISTS`/`NOT EXISTS`, or computing aggregates before joining.
- **JOINs** are generally faster when combining columns from multiple tables, though modern MySQL optimizers often rewrite simple `IN` / `EXISTS` subqueries into semi-joins automatically.

---

## 6. Files in This Repository

- [subqueries.sql](./subqueries.sql) — Complete runnable MySQL script with sample tables (`departments`, `employees`, `projects`), seed data, and examples for all subquery types.
