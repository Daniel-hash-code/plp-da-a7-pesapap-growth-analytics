-- PesaPap Growth Analytics (SQLite)
-- Questions a-h are analyst-developed because original wording was absent from the assignment copy.

-- QUERY: validation
-- Business question: How many transactions predate the associated user's signup date?
SELECT COUNT(*) AS total_transactions,
       SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS pre_signup_transactions,
       ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pre_signup_pct,
       COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END) AS affected_users
FROM transactions t JOIN users u ON u.user_id=t.user_id;

-- QUERY: a
-- Business question: How many users, transactions and gross transaction value were recorded?
SELECT (SELECT COUNT(*) FROM users) AS total_users, COUNT(*) AS total_transactions,
       ROUND(SUM(amount),2) AS gross_transaction_value FROM transactions;

-- QUERY: b
-- Business question: Which acquisition channels acquired the most users?
SELECT acquisition_channel, COUNT(*) AS users_acquired FROM users
GROUP BY acquisition_channel ORDER BY users_acquired DESC;

-- QUERY: c
-- Business question: Which counties generated the highest valid post-signup transaction value?
SELECT u.county, COUNT(t.txn_id) AS valid_transactions, ROUND(SUM(t.amount),2) AS valid_value
FROM users u JOIN transactions t ON t.user_id=u.user_id
WHERE t.txn_date >= u.signup_date GROUP BY u.county ORDER BY valid_value DESC;

-- QUERY: d
-- Business question: Which payment products contribute the most valid transaction value?
SELECT t.product, COUNT(*) AS valid_transactions, ROUND(SUM(t.amount),2) AS valid_value
FROM transactions t JOIN users u ON u.user_id=t.user_id
WHERE t.txn_date >= u.signup_date GROUP BY t.product ORDER BY valid_value DESC;

-- QUERY: e
-- Business question: What is the monthly trend in valid post-signup transaction count and value?
SELECT strftime('%Y-%m',t.txn_date) AS month, COUNT(*) AS transaction_count,
       ROUND(SUM(t.amount),2) AS transaction_value
FROM transactions t JOIN users u ON u.user_id=t.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY strftime('%Y-%m',t.txn_date) ORDER BY month;

-- QUERY: f
-- Business question: Which users have the highest valid post-signup frequency and monetary value?
SELECT u.user_id,u.county,u.acquisition_channel,COUNT(t.txn_id) AS frequency,
       ROUND(SUM(t.amount),2) AS monetary_value
FROM users u JOIN transactions t ON t.user_id=u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.user_id,u.county,u.acquisition_channel
ORDER BY monetary_value DESC,frequency DESC LIMIT 20;

-- QUERY: g
-- Business question: How does monthly valid transaction value compare with the previous month?
WITH monthly AS (
 SELECT strftime('%Y-%m',t.txn_date) AS month,SUM(t.amount) AS value
 FROM transactions t JOIN users u ON u.user_id=t.user_id
 WHERE t.txn_date >= u.signup_date GROUP BY strftime('%Y-%m',t.txn_date)
), lagged AS (
 SELECT month,value,LAG(value) OVER (ORDER BY month) AS previous_value FROM monthly
)
SELECT month,ROUND(value,2) AS transaction_value,ROUND(previous_value,2) AS previous_value,
 CASE WHEN previous_value IS NULL THEN 'No prior month'
      WHEN value>previous_value THEN 'Growth'
      WHEN value<previous_value THEN 'Decline' ELSE 'No change' END AS direction
FROM lagged ORDER BY month;

-- QUERY: h
-- Business question: How do monthly active users and transaction counts compare with the prior month?
WITH monthly AS (
 SELECT strftime('%Y-%m',t.txn_date) AS month,COUNT(DISTINCT t.user_id) AS mau,COUNT(*) AS txn_count
 FROM transactions t JOIN users u ON u.user_id=t.user_id
 WHERE t.txn_date >= u.signup_date GROUP BY strftime('%Y-%m',t.txn_date)
), lagged AS (
 SELECT month,mau,txn_count,LAG(mau) OVER (ORDER BY month) AS prior_mau,
        LAG(txn_count) OVER (ORDER BY month) AS prior_txn FROM monthly
)
SELECT month,mau,prior_mau,txn_count,prior_txn,
 CASE WHEN prior_mau IS NULL THEN 'No prior month' WHEN mau>prior_mau THEN 'Growth'
      WHEN mau<prior_mau THEN 'Decline' ELSE 'No change' END AS mau_direction,
 CASE WHEN prior_txn IS NULL THEN 'No prior month' WHEN txn_count>prior_txn THEN 'Growth'
      WHEN txn_count<prior_txn THEN 'Decline' ELSE 'No change' END AS txn_direction
FROM lagged ORDER BY month;
