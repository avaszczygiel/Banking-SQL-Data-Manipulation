-- ============================================================
-- Banking Database SQL: Joins, Unions & Data Manipulation
-- Author: Ava Szczygiel
-- Tools: MySQL 8.0
-- Description: Applies aggregation, multi-table joins, UNION,
--              and DML operations (INSERT, UPDATE, DELETE) to
--              a banking database of customers, accounts,
--              branches, and transactions. Also demonstrates
--              ACID-compliant transaction control with SAVEPOINT
--              and ROLLBACK.
-- ============================================================

USE aa630_m5_activity;

-- ============================================================
-- PART 1: WARM-UP — AGGREGATION & FILTERING REVIEW
-- ============================================================

-- 1.1: All deposit transactions for account #2, newest to oldest
-- Business Question: What is the deposit history for account #2?
-- Technique: WHERE with multiple conditions; ORDER BY DESC for reverse chronology

SELECT *
FROM transactions
WHERE account_id = 2
  AND transaction_type = 'Deposit'
ORDER BY transaction_date DESC;


-- 1.2: The 3 largest transactions across all accounts
-- Business Question: What are the highest-value transactions in the system?
-- Technique: ORDER BY amount DESC + LIMIT to return top N rows

SELECT *
FROM transactions
ORDER BY amount DESC
LIMIT 3;


-- 1.3: Total transaction amount per account, ranked highest to lowest
-- Business Question: Which accounts have the highest total transaction activity?
-- Technique: GROUP BY with SUM() aggregate; ORDER BY alias DESC

SELECT
    account_id,
    SUM(amount) AS total_transactions
FROM transactions
GROUP BY account_id
ORDER BY total_transactions DESC;


-- 1.4: Accounts with more than 3 transactions
-- Business Question: Which accounts are the most active?
-- Technique: GROUP BY with COUNT(); HAVING to filter on aggregate result

SELECT
    account_id,
    COUNT(*) AS transaction_count
FROM transactions
GROUP BY account_id
HAVING COUNT(*) > 3
ORDER BY transaction_count DESC;


-- ============================================================
-- PART 2: JOINS & UNIONS
-- ============================================================

-- 2.1: All accounts with customer full name and branch name (INNER JOIN)
-- Business Question: Which customers hold accounts and at which branches?
-- Technique: INNER JOIN across 3 tables — only returns matched records in all three
-- Note: Fixed join condition from original — accounts join to customers on
--       customer_id (not account_id), and to branches on branch_id

SELECT
    accounts.account_id,
    customers.first_name,
    customers.last_name,
    branches.branch_name
FROM accounts
INNER JOIN customers ON accounts.customer_id = customers.customer_id
INNER JOIN branches  ON accounts.branch_id   = branches.branch_id;


-- 2.2: All customers and their accounts, including customers with no accounts (LEFT JOIN)
-- Business Question: Are there customers who haven't opened an account yet?
-- Technique: LEFT JOIN keeps all customers; NULL appears in account columns for
--            customers with no matching account record

SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    accounts.account_id,
    accounts.account_type
FROM customers
LEFT JOIN accounts ON customers.customer_id = accounts.customer_id;


-- 2.3: All branches and their accounts, including branches with no accounts (RIGHT JOIN)
-- Business Question: Are there branches that haven't opened any accounts yet?
-- Technique: RIGHT JOIN keeps all branches; NULL appears in account columns for
--            branches with no accounts — useful for identifying underutilized locations

SELECT
    branches.branch_id,
    branches.branch_name,
    accounts.account_id,
    accounts.account_type
FROM accounts
RIGHT JOIN branches ON accounts.branch_id = branches.branch_id;


-- 2.4: All transactions for customer "John Doe" (multi-table JOIN)
-- Business Question: What is the full transaction history for a specific customer?
-- Technique: Chain two JOINs to connect transactions → accounts → customers;
--            WHERE filters to the specific customer by first and last name

SELECT
    transactions.transaction_id,
    transactions.transaction_type,
    transactions.amount,
    transactions.transaction_date
FROM transactions
JOIN accounts  ON transactions.account_id  = accounts.account_id
JOIN customers ON accounts.customer_id     = customers.customer_id
WHERE customers.first_name = 'John'
  AND customers.last_name  = 'Doe';


-- 2.5: Combine high-value account balances and high-value transactions (UNION)
-- Business Question: What accounts and transactions exceed $1,000 in value?
-- Technique: UNION merges two SELECT result sets into one list, removing duplicates.
--            The 'type' alias column identifies whether each row is an Account or Transaction.
--            Note: UNION removes duplicates; use UNION ALL to keep them.

SELECT account_id, balance, 'Account'     AS source_type
FROM accounts
WHERE balance > 1000
UNION
SELECT account_id, amount,  'Transaction' AS source_type
FROM transactions
WHERE amount > 1000;


-- ============================================================
-- PART 3: DATA MANIPULATION (INSERT, UPDATE, DELETE, TRANSACTION)
-- ============================================================

-- 3.1: Insert a new Checking account for customer_id 5 at branch_id 1 with $1,000 balance
-- Business Use: Onboarding a new account for an existing customer
-- Technique: INSERT INTO with explicit column list and VALUES

INSERT INTO accounts (customer_id, branch_id, account_type, balance)
VALUES (5, 1, 'Checking', 1000.00);


-- 3.2: Update account #10 balance to $5,000
-- Business Use: Manual balance correction or adjustment by operations team
-- Technique: UPDATE with WHERE to target a specific record — always confirm
--            with a SELECT before running UPDATE in production

UPDATE accounts
SET balance = 5000.00
WHERE account_id = 10;


-- 3.3a: Identify system error transactions (amount = -99) before deleting
-- Business Use: Audit data quality issues before cleanup
-- Best Practice: Always SELECT first to confirm what will be deleted

SELECT *
FROM transactions
WHERE amount = -99;


-- 3.3b: Delete all system error transactions (amount = -99)
-- Business Use: Remove corrupt or erroneous records from the transaction log
-- Technique: DELETE with WHERE + LIMIT (required by MySQL safe mode) to
--            prevent accidental bulk deletes

DELETE FROM transactions
WHERE amount = -99
LIMIT 100;


-- 3.4: ACID transaction — deposit with savepoint and selective rollback
-- Business Use: Safely process a deposit while protecting against a failed withdrawal
-- Technique: START TRANSACTION creates an atomic unit of work.
--            SAVEPOINT marks a restore point mid-transaction.
--            ROLLBACK TO SAVEPOINT undoes only the risky step (withdrawal),
--            preserving the deposit. COMMIT finalizes the deposit permanently.
-- Key Concept: This pattern ensures data integrity — partial failures don't
--              corrupt the database.

START TRANSACTION;

-- Step 1: Record the deposit
INSERT INTO transactions (account_id, transaction_type, amount, transaction_date)
VALUES (1, 'Deposit', 1000, CURDATE());

-- Step 2: Set a restore point before the risky operation
SAVEPOINT before_withdrawal;

-- Step 3: Attempt a $5,000 withdrawal (may overdraw the account)
UPDATE accounts
SET balance = balance - 5000
WHERE account_id = 1;

-- Step 4: Roll back only the withdrawal if it fails or overdraws
ROLLBACK TO SAVEPOINT before_withdrawal;

-- Step 5: Commit the deposit — it is now permanent
COMMIT;
