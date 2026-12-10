-- =====================================================================
--  RedFlag — Fraud Detection Submission -- Student: <Sumit Prakash>  |  Batch: DA-DS-OCT
USE redflag; 
-- =====================================================================
-- PATTERN 1 · VELOCITY FRAUD
-- What I'm looking for: users with 30+ transactions in a single day.
-- =====================================================================


SELECT user_id,
	   DATE(txn_time) AS alert_date, 
       count(*) as daily_txn_count
FROM transactions
GROUP BY user_id, 
		alert_date
HAVING  daily_txn_count  >= 30
ORDER BY daily_txn_count DESC;


--  My finding :- 50 suspect user-days flagged. 

--  Top 3 fraudsters by transaction count:---
--  user_id 14569  (60 txns on '2024-04-03' in a (single day),
--  user_id 14556  (60 txns on '2024-05-28' in a (single day),
--  user_id 14564  (59 txns on '2024-02-15' in a (single day).



-- =====================================================================
-- PATTERN 2 · Round-Amount Clustering 
-- What I'm looking for:- A single user_id with 15+ transactions where amount is exactly one of round-number amounts.
-- 100, 200, 500, 1000, 2000, 5000, 10000. 
-- Expected suspects: ~50
-- =====================================================================

SELECT 
    user_id, 
    COUNT(*) AS total_transactions,
    sum(amount) AS total_amount
FROM transactions
WHERE amount IN ( 100, 200, 500,1000, 2000, 5000, 10000)
GROUP BY user_id
HAVING COUNT(*) >= 15
ORDER BY total_transactions DESC;

--  My finding :- 25 suspect : Money launderers  flagged. 
--  Top fraudsters by : Money launderers:--
--  Top 3 user had 30 suspicious transactions each
--  Another 3 users had 29 suspicious transactions each.
--  The top 3 represent 12% of the 25 identified users.



-- =====================================================================
-- PATTERN 3· Card Testing 
-- What I'm looking for:-  
-- A single user_id with 30+ transactions under ₹10 in a single day.
-- If the purchase goes through, the card is still valid and the fraudster keeps it for a bigger operation.
-- If it fails, they move to the next card. 
-- Expected suspects: ~20-25
-- =====================================================================

SELECT 
	user_id , 
    DATE(txn_time) as single_date  , 
    count(*) AS small_transaction_count
FROM transactions
WHERE amount <= 10 
GROUP BY user_id , single_date
HAVING count(*) >= 30
ORDER BY  small_transaction_count DESC;


--  My finding :- 20 suspect :  Card Testing
--  Top fraudsters : 
--  User 14569 and user 14556 recorded the highest individual transaction counts, with 60 each.
--  March and April recorded the highest number of suspicious users, with 4 users each.
--  The total suspicious transactions are 950.



-- =====================================================================
-- PATTERN 4·Failed-Then-Succeeded 
-- What I'm looking for:-  A single user_id with 20+ transactions where status = 'FAILED'. 
-- followed by SUCCESS ones
-- Real users rarely have more than 2-3 failed transactions in an entire year
-- Expected suspects: ~25
-- =====================================================================

SELECT 
	t1.user_id, 
    COUNT(*) AS suspicious_pairs
FROM transactions t1
JOIN transactions t2
ON t1.user_id = t2.user_id
AND t1.amount = t2.amount
WHERE 
t1.status = 'FAILED'
AND t2.status = 'SUCCESS' 
AND t2.txn_time > t1.txn_time
AND TIMESTAMPDIFF(SECOND, t1.txn_time, t2.txn_time) <= 120
GROUP BY t1.user_id
HAVING COUNT(*) >= 20
ORDER BY suspicious_pairs DESC;



--  My finding :- 25 suspect :  Failed-Then-Succeeded 
--  Top fraudsters : 
--  User 14595 recorded the highest count, with 35 transactions.
--  Five users recorded 31 suspicious transactions each.
-- 706 total suspicious transactions across these users.



-- =====================================================================
-- PATTERN 5·Odd-Hour Concentration 
-- What I'm looking for:- A user_id where 80% or more of their transactions occur between 
-- 2 AM and 5 AM (hours 2, 3, 4) and they have at least 30 total transactions.
-- many card-cracking rings operate from Eastern Europe and the Americas 
-- Expected suspects: ~20
-- =====================================================================

SELECT 
	user_id , 
    SUM( 
	CASE WHEN HOUR(txn_time) between 2 and 4 
	then 1 else 0 end )  as Odd_time,
ROUND(
	SUM( 
	CASE WHEN HOUR(txn_time) between 2 and 4 
	then 1 else 0 end ) 
	/ count(*)*100
	,2)  AS Odd_time_percentage
    
FROM transactions
GROUP BY user_id 
Having SUM( 
		   CASE WHEN 
           HOUR(txn_time) between 
           2 and 4 then 1 else 0 end ) / 
           count(*)*100 >= 80
AND COUNT(*) >= 30;

--  My finding :- 20 suspect : Odd-Hour Concentration 
--  Top fraudsters : 
--  Highest transaction count: 58 (User 14608).
--  Most users have suspicious transaction counts between 38 and 46.
--  Total suspicious transactions: 826



-- =====================================================================
-- PATTERN 6 ·Mule Accounts  
-- What I'm looking for:- A user with 8 or more CREDIT transactions. 
-- followed by DEBIT transactions (money going out via UPI) within 30 minutes.
-- CREDIT is followed within 30 minutes by a DEBIT of at least 70% of the credit amount.

-- =====================================================================

--  A user with 8 or more CREDIT transactions. Not perfect, but flags most mules.
-- Expected suspects: ~20
SELECT 
	user_id , 
    count(*) as credit_trans,
    sum(amount) as total_trans_amount
FROM transactions 
WHERE txn_type = 'CREDIT'
GROUP BY user_id
HAVING count(*) >= 8;

-- A user with 5+ instances where a CREDIT is followed within 30  minutes by a DEBIT of at least 70% of the credit amount. 
-- Expected suspects: ~30
SELECT  
	user_id , 
	count(*) AS suspicious_count
FROM transactions t1
WHERE t1.txn_type = 'CREDIT'  
AND t1.payment_mode = 'NETBANKING'
AND EXISTS ( 
select 
	user_id 
FROM transactions t2
WHERE t2.txn_type = 'DEBIT'
AND t2.payment_mode = 'UPI'
AND t1.user_id = t2.user_id
AND t2.txn_time > t1.txn_time
AND TIMESTAMPDIFF(minute, t1.txn_time, t2.txn_time) <= 30
AND (t2.amount / t1.amount) *100 >= 70
)
GROUP BY user_id
HAVING count(*) >=5;

--  My finding :- 30 suspect : Odd-Hour Concentration 
--  Top fraudsters : 
--  Highest transaction count: 58 (User 14608).
--  Total suspicious transactions: 338. 



-- =====================================================================
-- PATTERN 7 ·Refund Abuse   
-- What I'm looking for:- : A user with 20+ total transactions AND a refund ratio (REFUNDS / TOTAL) greater than  40%.
-- Real users have refund rates below 5%
-- Expected suspects: ~24-25
-- =====================================================================

SELECT 
	user_id,
    count(*) as total_trans,
SUM(
	CASE WHEN
    txn_type = 'REFUND' THEN 1 ELSE 0 END)
    AS total_refunds,
ROUND(
	  SUM(
	  CASE WHEN txn_type ='REFUND' THEN 1 ELSE 0 END) 
	  / 
      COUNT(*)*100 , 2) AS refund_ratio
FROM transactions 
GROUP BY user_id 
HAVING count(*) >=20 
AND refund_ratio >40
ORDER BY refund_ratio DESC;


-- My finding :- 24 suspect :  Fraudsters running chargeback schemes 
-- Summary for  fraudsters : 
-- Highest refund ratio	64.10%
-- Lowest refund ratio	40.00%
-- User IDs 14657 and 14659 have the highest count (60).
-- Total suspicious transactions: 338. 
-- Potential risk: These users may be exploiting the refund process. 



-- =====================================================================
-- PATTERN 8 ·Merchant Collusion   
-- What I'm looking for:- :  A merchant where the top 5 users by volume account for more than 60% of the 
-- merchant's total transaction value. 
-- Expected suspects: ~15
-- =====================================================================

WITH each_user_total AS (
SELECT 
	merchant_id,
    user_id, 
    sum(amount) AS total_amt
FROM transactions 
GROUP BY  merchant_id, user_id
),


rank_user_total AS (
SELECT 
	user_id ,
	merchant_id,	
    total_amt,
ROW_NUMBER() OVER(
PARTITION BY merchant_id 
ORDER BY total_amt DESC) 
AS user_ranking
FROM each_user_total 
),

top_user_total AS (
SELECT 
	merchant_id , 
    sum(total_amt) AS total_five
FROM rank_user_total 
WHERE user_ranking BETWEEN 1 AND 5 
GROUP  BY merchant_id
),

merchant_total AS(
SELECT 
	merchant_id , 
    sum(amount) AS total_merc
FROM transactions 
GROUP BY  merchant_id)

SELECT 
	t.merchant_id,
    m.total_merc,
    t.total_five
FROM top_user_total t
INNER JOIN merchant_total m
ON t.merchant_id = m.merchant_id
WHERE (t.total_five / m.total_merc) * 100 > 60;

-- My finding :- 15 suspect :   Legitimate merchants have long tails of customers 
-- either a very niche B2B business ,or is colluding with those users to launder money.
-- Summary for  fraudsters : 
-- Highest volume: Merchant 12 – 2.18M.
-- Lowest volume: Merchant 15 – 1.28M.
-- Most merchants have relatively similar total volumes (1.3M–2.2M)



-- =====================================================================
-- PATTERN 9 ·Just-Under-Threshold (Structuring)   
-- What I'm looking for:- :  Indian banking regulations require enhanced KYC checks on transactions of ₹10,000 or above
-- at exactly ₹9,999 to avoid these checks.
-- Expected suspects: ~20 
-- =====================================================================
 
SELECT
	user_id ,	
    count(*) AS threshold_transaction_count,
    sum(amount) AS total_amt
FROM transactions 
where amount = 9999.00
group by user_id
having count(*) >= 10
ORDER BY threshold_transaction_count DESC;

-- My finding :- 20 suspect :    A user with 10 or more transactions at exactly ₹9,999.00. 
-- Summary for  fraudsters : 
-- Highest volume: User 14680 and 14690 – 25 transactions each.
-- Lowest volume: User 14683 and 14688 – 10 transactions each.
-- Users repeatedly making transactions of ₹9,999 instead of crossing the ₹10,000 threshold.



-- =====================================================================
-- PATTERN 10 ·Dormant-Then-Active
-- What I'm looking for:- : A user who has a gap of 90+ days between two consecutive transactions, followed by 15+ 
-- transactions after the gap.
-- Expected suspects: ~25-27
-- =====================================================================


SELECT  
	a.user_id,
	count(*) AS  burst_suddenly
FROM 
(SELECT 
	user_id ,
    txn_time, 
	LAG(txn_time) OVER(PARTITION BY user_id ORDER BY txn_time ASC) AS previous_date 
FROM transactions 
) AS a 
JOIN transactions b
ON a.user_id = b.user_id
AND b.txn_time >= a.txn_time
wHERE TIMESTAMPDIFF(DAY, a.previous_date, a.txn_time) >= 90 
GROUP BY a.user_id
HAVING burst_suddenly >= 15
ORDER BY a.user_id;

-- My finding :- 26 suspect : An account that was completely inactive for 90+ days and 
-- then suddenly bursts with 15+ transactions
-- Summary for  fraudsters : 
-- Highest volume: user 14526 – 55 transactions.
-- Lowest volume : user 14700 – 17 transactions.
-- Accounts inactive for 90+ days that suddenly show 15+ transactions in a short period may indicate Account Takeover (ATO).



-- =====================================================================
-- PATTERN 11 · Velocity Spike 
-- What I'm looking for:- : A user whose peak monthly transaction count is at least 5x their average monthly 
-- transaction count (and peak is at least 20 transactions). 
-- Expected suspects: ~35-45
-- =====================================================================

WITH monthly_transactions AS (
SELECT 
	user_id , 
	date_format(txn_time , '%Y-%m') AS months , 
    count(*) AS user_m_count
FROM transactions 
GROUP BY user_id , months) ,


avg_transactons AS(
SELECT
	user_id , 
sum(user_m_count)/ (SELECT 
	count( DISTINCT date_format(txn_time, '%Y-%m'))
		FROM transactions) AS avg_trans , 
           max(user_m_count) AS peak_trans
FROM monthly_transactions
GROUP BY user_id
HAVING peak_trans >= 20
 )

SELECT user_id,avg_trans,peak_trans,round((peak_trans / avg_trans),2) as Spike_ratio
FROM  avg_transactons
WHERE peak_trans / avg_trans >= 5
ORDER BY spike_ratio DESC;



-- My finding :- 66 suspect : 
-- Summary for  fraudsters : : A user's transaction rate suddenly spikes to many multiples of their historical average
-- Highest volume:  21 users have a ratio of exactly 6.



-- =====================================================================
-- PATTERN 12 · Geographic Impossibility 
-- What I'm looking for:- :  A user_id where at least one pair of consecutive transactions occurs in different cities 
-- within 60 minutes of each other.
-- Expected suspects: ~15
-- =====================================================================

WITH previous_info AS (
SELECT 
	user_id , 
    city, 
    txn_time,
    
LAG(city) OVER (
	PARTITION BY user_id ORDER BY txn_time) AS previous_city ,
LAG(txn_time) OVER (	
	PARTITION BY user_id ORDER BY txn_time) AS previous_txn_time
    
from transactions)
SELECT * FROM previous_info                 -- 15 unique user IDs: 14741–14755.-- 
WHERE city <> previous_city
AND TIMESTAMPDIFF(MINUTE,previous_txn_time , txn_time) <=60;


-- My finding :- 15 suspect : 
-- Summary for  fraudsters :  A user's transaction rate suddenly spikes to many multiples of their historical average
-- 15 unique user IDs: 14741–14755.
-- Several transactions show two different locations within just 15–50 minutes. 
-- User 14750: Highest-priority anomaly. Two different cities appear within just 2 minutes.
-- User 14743: Multiple location mismatches across 7 records.
-- This may indicate impossible travel, suspicious login activity, or account sharing.










   

















