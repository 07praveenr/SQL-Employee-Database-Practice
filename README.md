<div align="center">
# SQL-Employee-Database-Practice
</div>



## 📑 Table of Contents

1. [About the Project](#-about-the-project)
2. [Data Model](#-data-model)
3. [Setup Script](#-setup-script)
4. [Questions and Solutions](#-questions-and-solutions)
5. [Key Points and Findings](#-key-points-and-findings)
6. [SQL Concepts Covered](#-sql-concepts-covered)
7. [Possible Improvements](#-possible-improvements)
8. [How to Run](#-how-to-run)
9. [Repository Structure](#-repository-structure)
10. [Author](#-author)

---

## 📌 About the Project

This repository holds my **Task 04** SQL practice in **Microsoft SQL Server**. I built a small employee database, linked two tables with a **foreign key**, and answered 13 questions on aggregation, joins, subqueries, date formatting, temporary tables, duplicate detection and procedural T-SQL.

| Detail | Value |
|---|---|
| Database | `EmployeeDB3` |
| Platform | Microsoft SQL Server |
| IDE | SQL Server Management Studio (SSMS) |
| Tables | `Department`, `Employees` |
| Questions solved | 13 |

---

## 🗺 Data Model

One department has many employees (**one-to-many**).

```
┌──────────────────┐            ┌─────────────────────────┐
│    Department    │            │        Employees        │
├──────────────────┤            ├─────────────────────────┤
│ DepartmentID (PK)│ 1 ──────< ∞│ ID                      │
│ DepartmentName   │            │ Name                    │
└──────────────────┘            │ Dob                     │
                                │ Salary                  │
                                │ City                    │
                                │ DepartmentID (FK)       │
                                └─────────────────────────┘
```

**Department data**

| DepartmentID | DepartmentName |
|---|---|
| 1 | IT |
| 2 | Comp |
| 3 | Civil |
| 4 | Sales |
| 5 | *(blank)* |

---

## ⚙ Setup Script

```sql
USE EmployeeDB3;

-- Create the Department table
CREATE TABLE Department (
    DepartmentID   INT PRIMARY KEY,
    DepartmentName VARCHAR(30)
);

INSERT INTO Department VALUES
(1, 'IT'), (2, 'Comp'), (3, 'Civil'), (4, 'Sales'), (5, '');

-- Link Employees to Department with a foreign key
ALTER TABLE Employees
ADD DepartmentID INT,
CONSTRAINT fk_emp_dept FOREIGN KEY (DepartmentID)
REFERENCES Department(DepartmentID);
```

> 💡 The new `DepartmentID` column is `NULL` for any employee that existed before the `ALTER`. This is used later in Q10.

---

## 💡 Questions and Solutions

### Q1. Department name and highest salary in each department
```sql
SELECT d.DepartmentName, MAX(e.Salary) AS Max_salary
FROM Employees e
JOIN Department d ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName;
```

---

### Q2. Count employees earning more than the IT department's average salary
```sql
SELECT COUNT(*) AS Employees
FROM Employees
WHERE Salary > (SELECT AVG(Salary)
                FROM Employees
                WHERE DepartmentID = 1);
```
> 💡 A **scalar subquery** returns one value (the IT average) that the outer query compares against.

---

### Q3. Employees born in August
```sql
SELECT *
FROM Employees
WHERE MONTH(Dob) = 8;
```

---

### Q4. Show the date of birth as `Friday,23 June,1995`
```sql
SELECT *, FORMAT(Dob, 'dddd,dd MMMM,yyyy') AS Formatted_date
FROM Employees;
```
> 💡 `FORMAT()` with a custom pattern gives the weekday name, day, month name and year.

---

### Q5. Employees older than 'Rajeshreekumari'
```sql
SELECT *
FROM Employees
WHERE Dob < (SELECT Dob FROM Employees WHERE Name = 'Rajeshreekumari');
```
> 💡 An earlier date of birth means an older person, so the comparison is `<`.

---

### Q6. Create a temp table `#Emp` from `Employees`
```sql
SELECT *
INTO #Emp
FROM Employees;
```
> 💡 `SELECT ... INTO` creates the table and copies the rows in one step. The `#` prefix makes it a **temporary table** that is dropped when the session ends.

---

### Q7. Insert more records
```sql
INSERT INTO Employees VALUES
('E13', 'Vaishali', '1985-03-23', 25000, 'Surat', 3),
('E14', 'Laxmi',    '1973-02-14', 18000, 'Anand', 3),
('E15', 'Shivali',  '1990-09-05', 20000, '',      5);
```

---

### Q8. Find duplicate records
```sql
SELECT Name, COUNT(*) AS Duplicate_Count
FROM Employees
GROUP BY Name
HAVING COUNT(*) > 1;
```
> 💡 `HAVING` filters **after** grouping, while `WHERE` filters rows **before** grouping.

---

### Q9. Insert the missing records into `#Emp`
```sql
INSERT INTO #Emp
SELECT *
FROM Employees
WHERE ID NOT IN (SELECT ID FROM #Emp);
```
> 💡 This syncs the temp table with the main table by adding only the rows it does not have yet.

---

### Q10. Employees who do not belong to any department
```sql
SELECT *
FROM Employees
WHERE DepartmentID IS NULL;
```
> ⚠️ Always use `IS NULL`. `= NULL` never matches anything in SQL.

---

### Q11. Employees earning less than their own department's average
```sql
SELECT e.Name, e.Salary, d.DepartmentName
FROM Employees e
JOIN Department d ON d.DepartmentID = e.DepartmentID
WHERE e.Salary < (SELECT AVG(Salary)
                  FROM Employees
                  WHERE DepartmentID = e.DepartmentID);
```
> 💡 This is a **correlated subquery**. The inner query runs once per employee and uses that employee's `DepartmentID`.

---

### Q12. A loop that prints all alphabets
```sql
DECLARE @letter CHAR(1) = 'A';

WHILE @letter <= 'Z'
BEGIN
    PRINT @letter;
    SET @letter = CHAR(ASCII(@letter) + 1);
END;
```
> 💡 `ASCII()` converts the letter to its number, and `CHAR()` converts the number+1 back to the next letter.

---

## 🔍 Key Points and Findings

**About the data**

- 🧩 **Employees from before the `ALTER` have no department.** Adding a column fills existing rows with `NULL`, which is why Q10 can return rows even though every new insert has a department.
- 👯 **Duplicate names exist in the data.** For example, **Shivali** appears twice (`E12` in Comp and `E15` in department 5), but they are different employees with different IDs and dates of birth. Duplicate *names* are not duplicate *records*, so a true duplicate check should compare several columns.
- 🕳 **Department 5 has a blank name.** The foreign key accepts it because the ID exists, but a blank name is poor data quality and would show as an empty label in reports.
- 📅 **Two employees share the date of birth `2000-03-09`** (Parin and Jyoti, both in Gandhinagar), which is a good test case for age comparisons such as Q5.

**About the SQL**

- 🔗 A **foreign key** stops you from inserting a `DepartmentID` that does not exist in `Department`, which keeps the data consistent.
- 🔁 A **correlated subquery** (Q11) compares each row against a value computed for its own group, something a plain `GROUP BY` cannot do on its own.
- 🧪 A **temp table** is a safe place to test changes without touching the real table.
- ⚖ `WHERE` filters rows, `HAVING` filters groups. Mixing them up is a common beginner error.
- 🕒 `FORMAT()` is flexible but slower than `CONVERT()` on large tables, so use it for display only.

---

## 🧠 SQL Concepts Covered

| Concept | Used in |
|---|---|
| Primary key and foreign key constraints | Setup |
| `ALTER TABLE ... ADD` | Setup |
| `JOIN` | Q1, Q11 |
| `GROUP BY` with `MAX` | Q1 |
| Scalar subquery | Q2, Q5 |
| Correlated subquery | Q11 |
| Date functions (`MONTH`, `FORMAT`) | Q3, Q4 |
| Date comparison | Q5 |
| Temporary tables (`SELECT INTO`, `#table`) | Q6, Q9 |
| `INSERT ... VALUES` and `INSERT ... SELECT` | Q7, Q9 |
| `GROUP BY` with `HAVING` | Q8 |
| `NOT IN` | Q9 |
| `IS NULL` | Q10 |
| Variables and `WHILE` loop | Q12 |
| `ASCII()` and `CHAR()` | Q12 |

---

## 🚀 Possible Improvements

| Current approach | Better approach |
|---|---|
| `WHERE ID NOT IN (SELECT ID ...)` | `NOT EXISTS`, which handles `NULL` values safely |
| `JOIN` in Q1 and Q11 | `LEFT JOIN` if employees with no department should also be listed |
| Searching `Name = 'Rajeshreekumari'` | Search by `ID`, because names can repeat |
| Blank department name (`''`) | Store `NULL`, or remove the row |
| `MONTH(Dob) = 8` | Fine for small tables. On large tables, a date range lets SQL Server use an index |

---

## ▶ How to Run

1. Install **SQL Server** and **SSMS**.
2. Create the database and the `Employees` table, or restore your own `EmployeeDB3`.
3. Open `Task04.sql` in SSMS.
4. Run the setup section first (`CREATE TABLE`, `INSERT`, `ALTER TABLE`).
5. Select one query at a time and press **F5**.

> ⚠️ Run the `ALTER TABLE` and the `INSERT` statements **only once**. Running them again gives "column already exists" or primary key errors.
>
> ℹ️ `#Emp` is a temporary table. Run Q6 and Q9 in the **same query window**, or it will not exist.

---

## 📁 Repository Structure

```
SQL-Task-04/
│
├── Task04.sql      # All queries
├── SQL_04.docx     # Task questions
└── README.md       # Project documentation
```

---

## 🙋 Author

**Praveen R**

Aspiring Data Analyst | SQL | Power BI | Excel

[![GitHub](https://img.shields.io/badge/GitHub-07praveenr-181717?style=flat&logo=github)](https://github.com/07praveenr)

---

<div align="center">

⭐ If you found this helpful, please give the repo a star! ⭐

</div>
