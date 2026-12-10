# RedFlag.sql
## SQL-Based Fraud Detection & Red Flag Analysis

This project focuses on identifying potentially fraudulent transactions and suspicious customer behaviour using SQL and transaction-level data. The analysis involves developing multiple red-flag detection queries to uncover unusual transaction patterns, including round-amount transactions, frequent low-value payments, repeated failed transactions, unusual transaction timings, suspicious refund activity, potential money mule behaviour, merchant concentration, location changes, long inactivity followed by sudden activity, and sudden spikes in monthly transaction frequency.

Using MySQL, I applied CTEs, joins, subqueries, aggregate functions, window functions, CASE statements, date-time functions, and conditional filtering to investigate transaction patterns and identify high-risk users. The objective is to transform raw transaction data into actionable insights that can support fraud monitoring, risk assessment, and further investigation.

**Key Skills:** SQL, MySQL, Fraud Analytics, Data Analysis, CTEs, Window Functions, Joins, Subqueries, Aggregations.


📸 Project Screenshots
Screenshots of selected SQL queries are available in the screenshots folder.
These demonstrate the execution of fraud detection queries and their corresponding results.


## 📚 Key Learnings

Through this project, I gained hands-on experience in:

- Writing complex SQL queries to investigate transaction data.
- Analysing transaction patterns to identify unusual user behaviour.
- Using aggregate functions, conditional logic, and subqueries.
- Working with CTEs and window functions for advanced data analysis.
- Applying date and time functions to detect suspicious activity.
- Developing SQL-based red-flag checks for potential fraud detection.
- Translating raw transaction data into meaningful business insights.
- Understanding how data analytics supports fraud monitoring and risk assessment.


| Problem | Red-Flag Question |
|---|---|
| **P1** | **Velocity Fraud:** Identify users making 30 or more transactions in a single day. |
| **P2** | **Round-Amount Clustering:** Identify users making 15 or more transactions using specific round amounts (₹100, ₹200, ₹500, ₹1,000, etc.). |
| **P3** | **Card Testing:** Identify users making 30 or more low-value transactions (below ₹10) in a single day. |
| **P4** | **Failed-Then-Succeeded:** Identify users with repeated failed transactions followed by successful transactions, potentially indicating suspicious payment attempts. |
| **P5** | **Odd-Hour Concentration:** Identify users whose transaction activity is unusually concentrated between 2 AM and 4 AM. |
| **P6** | **Mule Accounts:** Identify users receiving an unusually high number of credit transactions, potentially indicating suspicious fund movement. |
| **P7** | **Refund Abuse:** Identify users with unusually high refund amounts and refund ratios exceeding 40%. |
| **P8** | **Merchant Collusion:** Identify merchants where the top five users contribute more than 60% of transaction volume. |
| **P9** | **Just-Under-Threshold:** Identify users making 10 or more transactions of exactly ₹9,999. |
| **P10** | **Dormant-Then-Active:** Identify users who resume activity after at least 90 days of inactivity and subsequently make 15 or more transactions. |
| **P11** | **Velocity Spike:** Identify users whose peak monthly transaction count is at least five times their average monthly transaction count. |
| **P12** | **Geographic Impossibility:** Identify users making transactions from different cities within 60 minutes. |


📊 Dataset Information
Dataset: Simulated Indian fintech transactions
Total Transactions: Approximately 200,000
Unique Users: Approximately 14,700
Time Period: January 2024 – June 2024
Database Name: redflag
Main Table: transactions
The original dataset is provided separately by The Unlox Academy.

👩‍💻 Author
Sumit Prakash.

Data Analytics and Data Science Student
