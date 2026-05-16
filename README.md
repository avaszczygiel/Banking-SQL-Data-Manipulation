# Banking Database SQL: Joins, Unions & Data Manipulation

## Project Overview
This project applies advanced SQL techniques to a banking database covering customers, accounts, branches, and transactions. It demonstrates multi-table joins (INNER, LEFT, RIGHT), UNION operations, and full DML (Data Manipulation Language) including INSERT, UPDATE, DELETE, and ACID-compliant transaction control using SAVEPOINT and ROLLBACK — skills directly applicable to financial systems, data pipelines, and database administration.

---

## Business Questions & Operations Covered

| Part | # | Description |
|------|---|-------------|
| 1 – Aggregation | 1.1 | Deposit history for a specific account, newest first |
| 1 – Aggregation | 1.2 | Top 3 largest transactions across all accounts |
| 1 – Aggregation | 1.3 | Total transaction volume per account, ranked |
| 1 – Aggregation | 1.4 | Identify the most active accounts (>3 transactions) |
| 2 – Joins | 2.1 | Accounts with customer names and branch info (INNER JOIN) |
| 2 – Joins | 2.2 | All customers including those without accounts (LEFT JOIN) |
| 2 – Joins | 2.3 | All branches including those with no accounts (RIGHT JOIN) |
| 2 – Joins | 2.4 | Full transaction history for a named customer (multi-JOIN) |
| 2 – Unions | 2.5 | Combine high-value accounts and transactions (UNION) |
| 3 – DML | 3.1 | Insert a new checking account for an existing customer |
| 3 – DML | 3.2 | Update an account balance |
| 3 – DML | 3.3 | Identify and delete corrupt system error records |
| 3 – Transactions | 3.4 | ACID transaction with SAVEPOINT and selective ROLLBACK |

---

## Database Schema

```
customers           accounts              branches
-----------         ----------            ----------
customer_id     ←→  customer_id           branch_id
first_name          account_id        ←→  branch_id (in accounts)
last_name           branch_id             branch_name
email               account_type          location
phone               balance

transactions
-----------
transaction_id
account_id      ←→  account_id (in accounts)
transaction_type
amount
transaction_date
```

---

## Key Concepts Demonstrated

### JOIN Types
| Join | Behavior |
|------|----------|
| `INNER JOIN` | Only rows with matches in all joined tables |
| `LEFT JOIN` | All rows from left table; NULL for unmatched right rows |
| `RIGHT JOIN` | All rows from right table; NULL for unmatched left rows |
| Multi-table `JOIN` | Chain joins to connect 3+ tables for complex queries |

### UNION
- Merges two `SELECT` result sets into one list
- Removes duplicate rows by default (`UNION ALL` keeps them)
- Both `SELECT` statements must have the same number of columns and compatible types

### Transaction Control (ACID)
| Command | Purpose |
|---------|---------|
| `START TRANSACTION` | Begin an atomic unit of work |
| `SAVEPOINT` | Mark a restore point within a transaction |
| `ROLLBACK TO SAVEPOINT` | Undo only operations after the savepoint |
| `COMMIT` | Permanently save all committed changes |

---

## Files

```
banking-sql-data-manipulation/
├── README.md
├── queries/
│   └── analysis_queries.sql    ← All queries with detailed comments
└── data/
    └── database_schema.sql     ← Full banking database schema and seed data
```

---

## How to Run

1. Install [MySQL](https://dev.mysql.com/downloads/) or use MySQL Workbench
2. Run `data/database_schema.sql` to create and populate the database
3. Open `queries/analysis_queries.sql` and run each section individually
4. For Part 3 DML operations — run on a test/dev database, not production

---

## Tools Used
- **MySQL 8.0**
- **MySQL Workbench**

---

## About
Academic project completed as part of MBA coursework in Business Analytics at Bryant University.
