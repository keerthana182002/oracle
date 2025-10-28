--  Find the total, average, minimum, and maximum credit limit of all customers.
SELECT SUM(CUST_CREDIT_LIMIT),AVG(CUST_CREDIT_LIMIT),MIN(CUST_CREDIT_LIMIT),MAX(CUST_CREDIT_LIMIT)FROM SH.CUSTOMERS;
-- Count the number of customers in each income level.
SELECT
    CUST_INCOME_LEVEL,
    COUNT(*)
FROM
    SH.CUSTOMERS
GROUP BY
    CUST_INCOME_LEVEL;
--Show total credit limit by state and country.

SELECT
    CUST_STATE_PROVINCE,
    COUNTRY_ID,
    SUM(CUST_CREDIT_LIMIT)
FROM
    SH.CUSTOMERS
GROUP BY
    CUST_STATE_PROVINCE,
    COUNTRY_ID;
-- Display average credit limit for each marital status and gender combination.

SELECT
    CUST_MARITAL_STATUS,
    CUST_GENDER,
    AVG(CUST_CREDIT_LIMIT)
FROM
    SH.CUSTOMERS
GROUP BY
    CUST_MARITAL_STATUS,
    CUST_GENDER;
-- Find the top 3 states with the highest average credit limit.
SELECT *
FROM (
    SELECT 
        CUST_STATE_PROVINCE,
        AVG(CUST_CREDIT_LIMIT) AS AVG_CREDIT,
        RANK() OVER (ORDER BY AVG(CUST_CREDIT_LIMIT) DESC) AS RN
    FROM 
        SH.CUSTOMERS
    GROUP BY 
        CUST_STATE_PROVINCE
)
WHERE RN <= 3;

-- Find the country with the maximum total customer credit limit.
SELECT COUNTRY_ID FROM (
    SELECT COUNTRY_ID,
        SUM(CUST_CREDIT_LIMIT) AS TOTAL_CREDIT_LIMIT,
        RANK() OVER (ORDER BY SUM(CUST_CREDIT_LIMIT) DESC) AS RN
    FROM 
        SH.CUSTOMERS
    GROUP BY 
        COUNTRY_ID
)
WHERE RN = 1;

-- Show the number of customers whose credit limit exceeds their state average.
SELECT COUNT(*) AS NUM_CUSTOMERS_ABOVE_AVG FROM SH.CUSTOMERS C WHERE  +C.CUST_CREDIT_LIMIT > (
SELECT AVG(CUST_CREDIT_LIMIT)FROM SH.CUSTOMERS WHERE CUST_STATE_PROVINCE = CUST_STATE_PROVINCE );


-- Calculate total and average credit limit for customers born after 1980.
SELECT 
    SUM(CUST_CREDIT_LIMIT) AS TOTAL_CREDIT_LIMIT,
    AVG(CUST_CREDIT_LIMIT) AS AVG_CREDIT_LIMIT
FROM 
    SH.CUSTOMERS
WHERE 
    CUST_BIRTH_DATE > TO_DATE('1980-12-31', 'YYYY-MM-DD');

-- Find states having more than 50 customers.
SELECT
    CUST_STATE_PROVINCE,
    COUNT(*) AS CUSTOMER_COUNT
FROM
    SH.CUSTOMERS
GROUP BY
    CUST_STATE_PROVINCE
HAVING
    COUNT(*) > 50;
-- List countries where the average credit limit is higher than the global average.
SELECT COUNTRY_ID,AVG(CUST_CREDIT_LIMIT) AS AVG_CREDIT
FROM
    SH.CUSTOMERS
GROUP BY
    COUNTRY_ID
HAVING
    AVG(CUST_CREDIT_LIMIT) > (
        SELECT
            AVG(CUST_CREDIT_LIMIT)
        FROM
            SH.CUSTOMERS
    );
-- Calculate the variance and standard deviation of customer credit limits by country.
SELECT 
    COUNTRY_ID,
    VAR_SAMP(CUST_CREDIT_LIMIT) AS VARIANCE_CREDIT,
    STDDEV(CUST_CREDIT_LIMIT) AS STDDEV_CREDIT
FROM SH.CUSTOMERS
GROUP BY COUNTRY_ID;
-- Find the state with the smallest range (max–min) in credit limits.
SELECT *
FROM (
    SELECT 
        CUST_STATE_PROVINCE,
        (MAX(CUST_CREDIT_LIMIT) - MIN(CUST_CREDIT_LIMIT)) AS RANGE_VALUE,
        RANK() OVER (ORDER BY (MAX(CUST_CREDIT_LIMIT) - MIN(CUST_CREDIT_LIMIT))) AS RN
    FROM SH.CUSTOMERS
    GROUP BY CUST_STATE_PROVINCE
)
WHERE RN = 1;
-- Show the total number of customers per income level and the percentage contribution of each.
SELECT 
    CUST_INCOME_LEVEL,
    COUNT(*) AS TOTAL_CUSTOMERS,
    ROUND((COUNT(*) * 100) / (SELECT COUNT(*) FROM SH.CUSTOMERS), 2) AS PERCENTAGE_CONTRIBUTION
FROM 
    SH.CUSTOMERS
GROUP BY 
    CUST_INCOME_LEVEL
ORDER BY 
    TOTAL_CUSTOMERS DESC;

--For each income level, find how many customers have NULL credit limits.
SELECT 
    CUST_INCOME_LEVEL,
    COUNT(*) AS CUSTOMER_INCOME,
    SUM(CASE WHEN CUST_CREDIT_LIMIT IS NULL THEN 1 ELSE 0 END) AS NULL_CREDIT_LIMIT
FROM 
    SH.CUSTOMERS
GROUP BY 
    CUST_INCOME_LEVEL
ORDER BY 
    NULL_CREDIT_LIMIT DESC;

-- Display countries where the sum of credit limits exceeds 10 million.
SELECT COUNTRY_ID,SUM(CUST_CREDIT_LIMIT)AS TOTAL_LIMIT FROM SH.CUSTOMERS GROUP BY COUNTRY_ID HAVING SUM (CUST_CREDIT_LIMIT)>1000000 ORDER BY TOTAL_LIMIT DESC;
-- Find the state that contributes the highest total credit limit to its country.
SELECT *
FROM (
    SELECT 
        COUNTRY_ID,
        CUST_STATE_PROVINCE,
        SUM(CUST_CREDIT_LIMIT) AS TOTAL_CREDIT,
        RANK() OVER (PARTITION BY COUNTRY_ID ORDER BY SUM(CUST_CREDIT_LIMIT) DESC) AS RN
    FROM SH.CUSTOMERS
    GROUP BY COUNTRY_ID, CUST_STATE_PROVINCE
)
WHERE RN = 1;

-- Show total credit limit per year of birth, sorted by total descending
select  sum(CUST_CREDIT_LIMIT)as TOTAL_CREDIT, CUST_YEAR_OF_BIRTH from sh.customers  group by CUST_YEAR_OF_BIRTH order by TOTAL_CREDIT DESC;
-- Identify customers who hold the maximum credit limit in their respective country.
SELECT * FROM (SELECT CUST_ID,COUNTRY_ID,MAX(CUST_CREDIT_LIMIT) OVER (PARTITION BY COUNTRY_ID)AS TOTAL_CREDIT FROM SH.CUSTOMERS) WHERE CUST_CREDIT_LIMIT=TOTAL_CREDIT;
SELECT CUST_CREDIT_LIMIT,
CUST_ID, COUNTRY_ID
FROM (
  SELECT CUST_ID, COUNTRY_ID,CUST_CREDIT_LIMIT, MAX(CUST_CREDIT_LIMIT) OVER (PARTITION BY COUNTRY_ID) AS TOTAL_CREDIT
  FROM SH.CUSTOMERS
)
WHERE CUST_CREDIT_LIMIT = TOTAL_CREDIT;

-- Show the difference between maximum and average credit limit per country.
SELECT COUNTRY_ID, MAX(CUST_CREDIT_LIMIT)-AVG(CUST_CREDIT_LIMIT) AS difference_LIMIT FROM SH.CUSTOMERS GROUP BY COUNTRY_ID
-- Display the overall rank of each state based on its total credit limit (using GROUP BY + analytic rank).
SELECT 
    CUST_STATE_PROVINCE,
    SUM(CUST_CREDIT_LIMIT) AS TOTAL_CREDIT,
    RANK() OVER (ORDER BY SUM(CUST_CREDIT_LIMIT) DESC) AS STATE_RANK
FROM SH.CUSTOMERS
GROUP BY CUST_STATE_PROVINCE;

-- For each income level, find how many customers have NULL credit limits.
SELECT 
    CUST_INCOME_LEVEL,
    COUNT(*) AS CUSTOMER_INCOME,
    SUM(CASE WHEN CUST_CREDIT_LIMIT IS NULL THEN 1 ELSE 0 END) AS NULL_CREDIT_LIMIT
FROM 
    SH.CUSTOMERS
GROUP BY 
    CUST_INCOME_LEVEL
ORDER BY 
    NULL_CREDIT_LIMIT DESC;

-- Display countries where the sum of credit limits exceeds 10 million.
SELECT COUNTRY_ID,SUM(CUST_CREDIT_LIMIT) AS TOTAL_LIMIT FROM SH.CUSTOMERS GROUP BY COUNTRY_ID HAVING SUM (TOTAL_LIMIT)ORDER BY TOTAL_LIMIT DESC;
-- Find the state that contributes the highest total credit limit to its country.
-- Show total credit limit per year of birth, sorted by total descending.
-- Identify customers who hold the maximum credit limit in their respective country.
-- Show the difference between maximum and average credit limit per country.
-- Display the overall rank of each state based on its total credit limit (using GROUP BY + analytic rank).
-- 📊 B. Analytical / Window Functions (30 Questions)

-- Assign row numbers to customers ordered by credit limit descending.
select cust_id,CUST_CREDIT_LIMIT,cust_first_name ,ROW_NUMBER()over(order by CUST_CREDIT_LIMIT desc)AS ROW_NUM from sh.customers;
-- Rank customers within each state by credit limit.
SELECT CUST_STATE_PROVINCE, CUST_CREDIT_LIMIT,ROW_NUMBER()OVER(PARTITION BY CUST_STATE_PROVINCE ORDER BY CUST_CREDIT_LIMIT DESC)AS ROW_NUM FROM SH.CUSTOMERS
-- Use DENSE_RANK() to find the top 5 credit holders per country.

SELECT *
FROM (
    SELECT 
        CUST_ID,
        CUST_FIRST_NAME,
        CUST_LAST_NAME,
        COUNTRY_ID,
        CUST_CREDIT_LIMIT,
        DENSE_RANK() OVER (
            PARTITION BY COUNTRY_ID
            ORDER BY CUST_CREDIT_LIMIT DESC
        ) AS RANK_IN_COUNTRY
    FROM SH.CUSTOMERS
    WHERE COUNTRY_ID IS NOT NULL
)
WHERE RANK_IN_COUNTRY <= 5
ORDER BY COUNTRY_ID, RANK_IN_COUNTRY;

-- Divide customers into 4 quartiles based on their credit limit using NTILE(4).
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_CREDIT_LIMIT,
    NTILE(4) OVER (ORDER BY CUST_CREDIT_LIMIT DESC) AS CREDIT_QUARTILE
FROM 
    SH.CUSTOMERS;

-- Calculate a running total of credit limits ordered by customer_id.
select CUST_CREDIT_LIMIT, cust_id ,sum(CUST_CREDIT_LIMIT)over (order by cust_id desc) from sh.customers ;
-- Show cumulative average credit limit by country.
select CUST_CREDIT_LIMIT, country_id,avg(CUST_CREDIT_LIMIT)over (order by COUNTRY_ID desc) from sh.customers ;

-- Compare each customer’s credit limit to the previous one using LAG().
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_CREDIT_LIMIT,
    LAG(CUST_CREDIT_LIMIT) OVER (ORDER BY CUST_ID) AS PREVIOUS_CREDIT_LIMIT,
    CUST_CREDIT_LIMIT - LAG(CUST_CREDIT_LIMIT) OVER (ORDER BY CUST_ID) AS DIFFERENCE
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_ID;

-- Show next customer’s credit limit using LEAD().
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_CREDIT_LIMIT,
    lead(CUST_CREDIT_LIMIT) OVER (ORDER BY CUST_ID) AS PREVIOUS_CREDIT_LIMIT,
    CUST_CREDIT_LIMIT - Lead(CUST_CREDIT_LIMIT) OVER (ORDER BY CUST_ID) AS DIFFERENCE
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_ID;

-- Display the difference between each customer’s credit limit and the previous one.
select cust_id , CUST_CREDIT_LIMIT, lag(CUST_CREDIT_LIMIT)over (order by cust_id desc)as cust_credit_pervious, 
-lag(CUST_CREDIT_LIMIT)over (order by cust_id desc) AS cust_difference from sh.customers order by cust_id;
-- For each country, display the first and last credit limit using FIRST_VALUE() and LAST_VALUE().
select 
country_id, first_name,last_name,CUST_CREDIT_LIMIT,
FIRST_VALUE(CUST_CREDIT_LIMIT)over(partition by COUNTRY_ID order by CUST_CREDIT_LIMIT ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING )AS first_value_CREDIT  
LAST_VALUE(CUST_CREDIT_LIMIT)over(partition by COUNTRY_ID order by CUST_CREDIT_LIMIT ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)AS LAST_value_CREDIT  
FROM 
SH.CUSTOMERS 
ORDER BY COUNTRY_ID, CUST_CREDIT_LIMIT
-- Compute percentage rank (PERCENT_RANK()) of customers based on credit limit.
select cust_id, CUST_CREDIT_LIMIT ,PERCENT_RANK()over(order by CUST_CREDIT_LIMIT)as  percentage from sh.customers order by CUST_CREDIT_LIMIT
-- Show each customer’s position in percentile (CUME_DIST() function).
select cust_id, CUST_CREDIT_LIMIT,cume_dist()over(order by CUST_CREDIT_LIMIT desc)from sh.customers order by  CUST_CREDIT_LIMIT desc
-- Display the difference between the maximum and current credit limit for each customer.
select cust_id, cust_first_name,cust_last_name, CUST_CREDIT_LIMIT, max(CUST_CREDIT_LIMIT)over() as max_cust , max(CUST_CREDIT_LIMIT)over()- CUST_CREDIT_LIMIT as cust_difference from sh.customers order by CUST_CREDIT_LIMIT desc;
-- Rank income levels by their average credit limit.
SELECT 
    CUST_INCOME_LEVEL,
    AVG(CUST_CREDIT_LIMIT) AS AVG_CREDIT_LIMIT,
    RANK() OVER (
        ORDER BY AVG(CUST_CREDIT_LIMIT) DESC
    ) AS RANK_BY_AVG_CREDIT
FROM 
    SH.CUSTOMERS
GROUP BY 
    CUST_INCOME_LEVEL
ORDER BY 
    RANK_BY_AVG_CREDIT;

-- Calculate the average credit limit over the last 10 customers (sliding window).
select cust_id,CUST_CREDIT_LIMIT,avg(CUST_CREDIT_LIMIT) over(order by cust_id 
rows between 9 preceding and current row) from sh.customers order by cust_id desc ;
       
-- For each state, calculate the cumulative total of credit limits ordered by city.
select CUST_STATE_PROVINCE, cust_city,CUST_CREDIT_LIMIT,sum(CUST_CREDIT_LIMIT)over(partition by CUST_STATE_PROVINCE order by cust_city ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) from sh.customers
-- Find customers whose credit limit equals the median credit limit (use PERCENTILE_CONT(0.5)).
select cust_id,CUST_CREDIT_LIMIT from sh.customers  where CUST_CREDIT_LIMIT=(select percentile_cont(0.5) within group (order by CUST_CREDIT_LIMIT)from sh.customers )
-- Display the highest 3 credit holders per state using ROW_NUMBER() and PARTITION BY.
select * from(select cust_id, cust_first_name,cust_state_province, CUST_CREDIT_LIMIT,ROW_number()over(partition by CUST_state_province order by CUST_CREDIT_LIMIT)as rn from sh.customers) where rn<=3;
-- Identify customers whose credit limit increased compared to previous row (using LAG).
select cust_id,CUST_CREDIT_LIMIT, LAG(CUST_CREDIT_LIMIT)over (order by cust_id)as pervios,CUST_CREDIT_LIMIT-LAG(CUST_CREDIT_LIMIT)over(order by cust_id) as differnces from sh.customers
-- Calculate moving average of credit limits with a window of 3.
select CUST_CREDIT_LIMIT, cust_id ,avg(CUST_CREDIT_LIMIT)over(order by cust_id ROWs between 2 preceding and current row) from sh.customers
-- Show cumulative percentage of total credit limit per country.
select CUST_CREDIT_LIMIT, COUNTRY_ID, sum(CUST_CREDIT_LIMIT) over (order by country_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)as cummulative from sh.customers
-- Rank customers by age (derived from CUST_YEAR_OF_BIRTH).

    SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_YEAR_OF_BIRTH,
    (EXTRACT(YEAR FROM SYSDATE) - CUST_YEAR_OF_BIRTH) AS AGE,
    RANK() OVER (
        ORDER BY (EXTRACT(YEAR FROM SYSDATE) - CUST_YEAR_OF_BIRTH) DESC
    ) AS AGE_RANK
FROM 
    SH.CUSTOMERS
ORDER BY 
    AGE_RANK;


-- Calculate difference in age between current and previous customer in the same  state
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_STATE_PROVINCE,
    CUST_YEAR_OF_BIRTH,
    (EXTRACT(YEAR FROM SYSDATE) - CUST_YEAR_OF_BIRTH) AS AGE,
    (EXTRACT(YEAR FROM SYSDATE) - CUST_YEAR_OF_BIRTH) 
        - LAG(EXTRACT(YEAR FROM SYSDATE) - CUST_YEAR_OF_BIRTH) 
          OVER (PARTITION BY CUST_STATE_PROVINCE ORDER BY CUST_ID) AS AGE_DIFF
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_STATE_PROVINCE, CUST_ID;


-- Use RANK() and DENSE_RANK() to show how ties are treated differently.
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_CREDIT_LIMIT,
    RANK() OVER (ORDER BY CUST_CREDIT_LIMIT DESC) AS RANK_NO,
    DENSE_RANK() OVER (ORDER BY CUST_CREDIT_LIMIT DESC) AS DENSE_RANK_NO
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_CREDIT_LIMIT DESC;

-- Compare each state’s average credit limit with country average using window partition.
SELECT 
    COUNTRY_ID,
    CUST_STATE_PROVINCE,
    AVG(CUST_CREDIT_LIMIT) AS STATE_AVG,
    AVG(AVG(CUST_CREDIT_LIMIT)) 
        OVER (PARTITION BY COUNTRY_ID) AS COUNTRY_AVG,
    AVG(CUST_CREDIT_LIMIT) 
        - AVG(AVG(CUST_CREDIT_LIMIT)) 
          OVER (PARTITION BY COUNTRY_ID) AS DIFF_FROM_COUNTRY_AVG
FROM 
    SH.CUSTOMERS
GROUP BY 
    COUNTRY_ID, CUST_STATE_PROVINCE
ORDER BY 
    COUNTRY_ID, STATE_AVG DESC;

-- Show total credit per state and also its rank within each country.
SELECT 
    COUNTRY_ID,
    CUST_STATE_PROVINCE,
    AVG(CUST_CREDIT_LIMIT) AS STATE_AVG,
    AVG(AVG(CUST_CREDIT_LIMIT)) 
        OVER (PARTITION BY COUNTRY_ID) AS COUNTRY_AVG,
    AVG(CUST_CREDIT_LIMIT) 
        - AVG(AVG(CUST_CREDIT_LIMIT)) 
          OVER (PARTITION BY COUNTRY_ID) AS DIFF_FROM_COUNTRY_AVG
FROM 
    SH.CUSTOMERS
GROUP BY 
    COUNTRY_ID, CUST_STATE_PROVINCE
ORDER BY 
    COUNTRY_ID, STATE_AVG DESC;

-- Find customers whose credit limit is above the 90th percentile of their income level.
SELECT *
FROM SH.CUSTOMERS C
WHERE C.CUST_CREDIT_LIMIT >
      (
        SELECT PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY C2.CUST_CREDIT_LIMIT)
        FROM SH.CUSTOMERS C2
        WHERE C2.CUST_INCOME_LEVEL = C.CUST_INCOME_LEVEL
      );

-- Display top 3 and bottom 3 customers per country by credit limit.
select cust_id, cust_credit_limit from (select cust_id, cust_credit_limit, row_number()over(partition by country_id order by cust_credit_limit)as top_customers,row_number()over(partition by country_id order by cust_credit_limit)as bottom_customers from sh.customers)where top_customer<=3 or where bottom<=3;
-- Calculate rolling sum of 5 customers’ credit limit within each country.
select cust_id, cust_credit_limit, country_id,sum(cust_credit_limit)over(partition by cust_credit_limit order by country_id rows between 5 preceding  and current row) from sh.customers
-- For each marital status, display the most and least wealthy customers using analytical functions
SELECT 
    CUST_MARITAL_STATUS,
    CUST_ID,
    CUST_CREDIT_LIMIT,
    FIRST_VALUE(CUST_ID) OVER (
        PARTITION BY CUST_MARITAL_STATUS 
        ORDER BY CUST_CREDIT_LIMIT DESC
    ) AS MOST_WEALTHY_CUST,
    FIRST_VALUE(CUST_ID) OVER (
        PARTITION BY CUST_MARITAL_STATUS 
        ORDER BY CUST_CREDIT_LIMIT ASC
    ) AS LEAST_WEALTHY_CUST
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_MARITAL_STATUS, CUST_CREDIT_LIMIT DESC;

-- 🧠 C. Conditional, CASE, and DECODE (10 Questions)
-- Categorize customers into income tiers: Platinum, Gold, Silver, Bronze.
select 
CUST_INCOME_LEVEL,
cust_id,
 case CUST_INCOME_LEVEL
 when 'very high' then 'platinum'
 when 'high' then 'gold'
 when 'medium' then 'Silver'
 when 'low' then 'bronze'
 else 'unclassfied'
 end as income_tier
 from sh.customers
 order by income_tier;
 

-- Display “High”, “Medium”, or “Low” income categories based on credit limit.
SELECT 
    CUST_ID,
    CUST_CREDIT_LIMIT,
    CASE 
        WHEN CUST_CREDIT_LIMIT >= 15000 THEN 'High'
        WHEN CUST_CREDIT_LIMIT BETWEEN 80000 AND 14999 THEN 'Medium'
        ELSE 'Low'
    END AS INCOME_CATEGORY
FROM 
    SH.CUSTOMERS
ORDER BY 
    CUST_CREDIT_LIMIT DESC;

-- Replace NULL income levels with “Unknown” using NVL
select CUST_id, nvl(cust_marital_status, 'unknown')as income_level from sh.customers
-- Show customer details and mark whether they have above-average credit limit or not.
select c.*,
case c.CUST_CREDIT_LIMIT>(SELECT avg(cust_credit_limit)
from sh.customers) 
then 'above_avg'
else ' below or below avg'
end as cust_marks
from sh.customers c

-- Use DECODE to convert marital status codes (S/M/D) into full text.
select cust_first_name,cust_last_name,cust_marital_status, DECODE(cust_marital_status, 

's','single','m',' married','d','divorced', 'unknwn')from sh.customers;


-- Use CASE to show age group (≤30, 31–50, >50) from CUST_YEAR_OF_BIRTH.
SELECT CUST_YEAR_OF_BIRTH,
case 
when CUST_YEAR_OF_BIRTH<1995 then 'low age'
when CUST_YEAR_OF_BIRTH  between 1974 and 1994 then ' medium age'
when CUST_YEAR_OF_BIRTH >1998 then 'high_age'

else  'unknow age' 
end as age_group
from sh.customers


-- Label customers as “Old Credit Holder” or “New Credit Holder” based on year of birth < 1980.
select cust_credit_limit, CUST_YEAR_OF_BIRTH,
case 
    when CUST_YEAR_OF_BIRTH >1980 then 'new credit holder'
    when CUST_YEAR_OF_BIRTH <1998 then 'old credit holder'
    else 'unknow holder'
    end as cust_lable
    from sh.customers
-- Create a loyalty tag — “Premium” if credit limit > 50,000 and income_level = ‘E’.
select cust_credit_limit, cust_income_level,
CASE 
     when cust_credit_limit>50000 and cust_income_level ='E' then 'premium'
     else 'standed'
     end as loyalty
     from sh.customers

-- Assign grades (A–F) based on credit limit range using CASE.
SELECT 
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_CREDIT_LIMIT,
    CASE
        WHEN CUST_CREDIT_LIMIT >= 80000 THEN 'A'
        WHEN CUST_CREDIT_LIMIT >= 60000 THEN 'B'
        WHEN CUST_CREDIT_LIMIT >= 40000 THEN 'C'
        WHEN CUST_CREDIT_LIMIT >= 20000 THEN 'D'
        ELSE 'F'
    END AS CREDIT_GRADE
FROM 
    SH.CUSTOMERS;

    

-- Show country, state, and number of premium customers using conditional aggregation.
SELECT 
    COUNTRY_ID,
    CUST_STATE_PROVINCE,
    COUNT(CASE 
              WHEN CUST_CREDIT_LIMIT > 50000 AND cust_INCOME_LEVEL = 'E' 
              THEN 1 
          END) AS PREMIUM_CUSTOMERS
FROM 
    SH.CUSTOMERS
GROUP BY 
    COUNTRY_ID,
    CUST_STATE_PROVINCE
ORDER BY
    COUNTRY_ID,
    CUST_STATE_PROVINCE;

-- 📅 D. Date & Conversion Functions (10 Questions)

-- Convert CUST_YEAR_OF_BIRTH to age as of today.

select CUST_YEAR_OF_BIRTH , cUst_id,EXTRACT(YEAR FROM SYSDATE)-CUST_YEAR_OF_BIRTH FROM SH.CUSTOMERS;
-- Display all customers born between 1980 and 1990.
SELECT CUST_ID,CUST_YEAR_OF_BIRTH FROM SH.CUSTOMERS WHERE CUST_YEAR_OF_BIRTH BETWEEN 1980 AND 1990;
-- CT CUST_YEAR_OF_BIRTH,TO_CHAR('DD MM YYYY')FROM SH.CUSTOMERS
-- Convert income level text (like 'A: Below 30,000') to numeric lower limit
SELECT 
    CUST_income_level,
    CASE 
        WHEN CUST_income_level LIKE 'A:%Below%' THEN 0
        WHEN CUST_income_level LIKE '%30,000–50,000%' THEN 30000
        WHEN CUST_income_level LIKE '%50,000–70,000%' THEN 50000
        ELSE NULL
    END AS lower_limit
FROM sh.customers;

-- Display customer birth decades (e.g., 1960s, 1970s).
SELECT 
CUST_YEAR_OF_BIRTH, CUST_ID,
TO_CHAR(FLOOR(CUST_YEAR_OF_BIRTH/10)*10)||'S'FROM SH.CUSTOMERS
-- Show customers grouped by age bracket (10-year intervals).
SELECT 
    FLOOR((EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth) / 10) * 10 AS age_bracket_start,
    FLOOR((EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth) / 10) * 10 + 9 AS age_bracket_end,
    COUNT(*) AS num_customers
FROM 
    sh.customers
GROUP BY 
    FLOOR((EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth) / 10)
ORDER BY 
    age_bracket_start;


-- Convert country_id to uppercase and state name to lowercase.
SELECT COUNTRY_ID,CUST_STATE_PROVINCE,UPPER(COUNTRY_ID),LOWER(CUST_STATE_PROVINCE) FROM SH.CUSTOMERS
-- Show customers where credit limit > average of their birth decade.
SELECT *
FROM (
    SELECT 
        cust_id,
        cust_first_name,
        cust_last_name,
        cust_year_of_birth,
        cust_credit_limit,
        FLOOR(cust_year_of_birth / 10) * 10 AS birth_decade,
        AVG(cust_credit_limit) OVER (PARTITION BY FLOOR(cust_year_of_birth / 10) * 10) AS avg_credit_decade
    FROM sh.customers
) t
WHERE cust_credit_limit > avg_credit_decade;


-- Convert all numeric credit limits to currency format $999,999.00.
SELECT 
    cust_id,
    cust_first_name,
    cust_last_name,
    TO_CHAR(cust_credit_limit, '$999,999.00') AS credit_limit_formatted
FROM 
    sh.customers;


-- Find customers whose credit limit was NULL and replace with average (using NVL).
SELECT 
    cust_id,
    cust_first_name,
    cust_last_name,
    NVL(
        cust_credit_limit,
        (SELECT AVG(cust_credit_limit) FROM sh.customers)
    ) AS credit_limit_filled
FROM 
    sh.customers;

-- 🔢 E. String Functions (10 Questions)
-- Show customers whose first and last name start with the same letter.
select CUST_FIRST_NAME,cust_last_name, cust_id,substr(cust_first_name,1,1) from sh.customers where SUBSTR(cust_first_name,1, 1) = SUBSTR(cust_last_name, 1, 1);

-- Display full names in “Last, First” format.
select cust_id,CUST_FIRST_NAME ||','|| CUST_LAST_NAME from sh.customers

-- Find customers whose last name ends with 'SON'.
select cust_id,cust_last_name from sh.customers where upper(cust_last_name) like '%son'
-- Display length of each customer’s full name.
select CUST_FIRST_NAME, cust_last_name , length(cust_first_name||''||cust_last_name) from sh.customers
-- Replace vowels in customer names with '*'.
SELECT 
    cust_first_name,
    REPLACE(
        REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(UPPER(cust_first_name), 'A', '*'),
                'E', '*'),
            'I', '*'),
        'O', '*'),
    'U', '*') AS replaced_name
FROM 
    sh.customers;

-- Show customers whose income level description contains ‘90’.
SELECT 
    cust_id,
    cust_first_name,
    cust_income_level
FROM 
    sh.customers
WHERE 
    cust_income_level LIKE '%90%';


-- Display initials of each customer (first letters of first and last name).
SELECT 
    cust_id,
    cust_first_name,
    cust_last_name,
    SUBSTR(cust_first_name, 1, 1) || SUBSTR(cust_last_name, 1, 1) AS initials
FROM 
    sh.customers;


-- Concatenate city and state to create full address.
select cust_city, cust_state_province,cust_city||'.'|| cust_state_province from sh.customers
-- Extract numeric value from income level using REGEXP_SUBSTR.
SELECT 
    cust_id,
    cust_income_level,
    TO_NUMBER(REGEXP_SUBSTR(cust_income_level, '\d+')) AS numeric_value
FROM 
    sh.customers;

-- 
SELECT 
    COUNT(*) AS num_customers
FROM 
    sh.customers
WHERE 
    LENGTH(cust_first_name) = 3;

-- 🧩 F. Joins with Analytical Logic (10 Questions)
-- Join SH.CUSTOMERS and SH.SALES to find customers with the highest sales totals.
SELECT 
    C.CUST_ID,
    C.CUST_FIRST_NAME,
    C.CUST_LAST_NAME,
    SUM(S.AMOUNT_SOLD) AS TOTAL_SALES
FROM 
    SH.CUSTOMERS C
JOIN 
    SH.SALES S
ON 
    C.CUST_ID = S.CUST_ID
GROUP BY 
    C.CUST_ID, C.CUST_FIRST_NAME, C.CUST_LAST_NAME
ORDER BY 
    TOTAL_SALES DESC;

-- For each customer, show their total sales amount and their rank within country.

SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.country_id,
    SUM(s.amount_sold) AS total_sales,
    RANK() OVER (
        PARTITION BY c.country_id 
        ORDER BY SUM(s.amount_sold) DESC
    ) AS sales_rank
FROM 
    sh.customers c
JOIN 
    sh.sales s
ON 
    c.cust_id = s.cust_id
GROUP BY 
    c.cust_id, c.cust_first_name, c.cust_last_name, c.country_id
ORDER BY 
    c.country_id, sales_rank;


-- Find customers who purchased more than average sales amount of their country.
SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.country_id,
    SUM(s.amount_sold) AS total_sales
FROM 
    sh.customers c
JOIN 
    sh.sales s
ON 
    c.cust_id = s.cust_id
GROUP BY 
    c.cust_id, c.cust_first_name, c.cust_last_name, c.country_id
HAVING 
    SUM(s.amount_sold) > (
        SELECT 
            AVG(SUM(s2.amount_sold))
        FROM 
            sh.customers c2
        JOIN 
            sh.sales s2
        ON 
            c2.cust_id = s2.cust_id
        WHERE 
            c2.country_id = c.country_id
        GROUP BY 
            c2.country_id
    )
ORDER BY 
    c.country_id, total_sales DESC;

-- Display top 3 spenders per state.
SELECT 
    cust_id,
    cust_first_name,
    cust_last_name,
    cust_state_province,
    total_sales,
    sales_rank
FROM (
    SELECT 
        c.cust_id,
        c.cust_first_name,
        c.cust_last_name,
        c.cust_state_province,
        SUM(s.amount_sold) AS total_sales,
        RANK() OVER (
            PARTITION BY c.cust_state_province 
            ORDER BY SUM(s.amount_sold) DESC
        ) AS sales_rank
    FROM 
        sh.customers c
    JOIN 
        sh.sales s 
    ON 
        c.cust_id = s.cust_id
    GROUP BY 
        c.cust_id, c.cust_first_name, c.cust_last_name, c.cust_state_province
)
WHERE sales_rank <= 3
ORDER BY cust_state_province, sales_rank;

-- Rank customers within each country by total sales quantity.
SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.country_id,
    SUM(s.quantity_sold) AS total_quantity,
    RANK() OVER (
        PARTITION BY c.country_id 
        ORDER BY SUM(s.quantity_sold) DESC
    ) AS qty_rank
FROM 
    sh.customers c
JOIN 
    sh.sales s
ON 
    c.cust_id = s.cust_id
GROUP BY 
    c.cust_id, c.cust_first_name, c.cust_last_name, c.country_id
ORDER BY 
    c.country_id, qty_rank;

-- Calculate each customer’s contribution percentage to country-level sales
.SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.country_id,
    SUM(s.amount_sold) AS total_sales,
    ROUND(
        100 * SUM(s.amount_sold) 
        / SUM(SUM(s.amount_sold)) OVER (PARTITION BY c.country_id),
        2
    ) AS pct_contribution
FROM 
    sh.customers c
JOIN 
    sh.sales s
ON 
    c.cust_id = s.cust_id
GROUP BY 
    c.cust_id, c.cust_first_name, c.cust_last_name, c.country_id
ORDER BY 
    c.country_id, pct_contribution DESC;

-- Identify customers whose sales have decreased compared to previous month.
SELECT 
    cust_id,
    TO_CHAR(sales_month, 'YYYY-MM') AS month,
    total_sales,
    prev_month_sales,
    total_sales - prev_month_sales AS sales_change
FROM (
    SELECT 
        c.cust_id,
        TRUNC(s.time_id, 'MM') AS sales_month,
        SUM(s.amount_sold) AS total_sales,
        LAG(SUM(s.amount_sold)) OVER (
            PARTITION BY c.cust_id 
            ORDER BY TRUNC(s.time_id, 'MM')
        ) AS prev_month_sales
    FROM 
        sh.customers c
    JOIN 
        sh.sales s
    ON 
        c.cust_id = s.cust_id
    GROUP BY 
        c.cust_id, TRUNC(s.time_id, 'MM')
)
WHERE total_sales < prev_month_sales
ORDER BY cust_id, sales_month;

-- Show customers who have never made a sale.
SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.country_id
FROM 
    sh.customers c
LEFT JOIN 
    sh.sales s
ON 
    c.cust_id = s.cust_id
WHERE 
    s.cust_id IS NULL
ORDER BY 
    c.cust_id;


-- Find correlation between credit limit and total sales (using GROUP BY + analytics)
.SELECT 
    CORR(c.cust_credit_limit, total_sales) AS corr_credit_sales
FROM (
    SELECT 
        c.cust_id,
        c.cust_credit_limit,
        SUM(s.amount_sold) AS total_sales
    FROM 
        sh.customers c
    JOIN 
        sh.sales s
    ON 
        c.cust_id = s.cust_id
    GROUP BY 
        c.cust_id, c.cust_credit_limit
);

-- Show moving average of monthly sales per customer.
SELECT 
    cust_id,
    TO_CHAR(sales_month, 'YYYY-MM') AS month,
    total_sales,
    ROUND(
        AVG(total_sales) OVER (
            PARTITION BY cust_id 
            ORDER BY sales_month 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_3_months
FROM (
    SELECT 
        c.cust_id,
        TRUNC(s.time_id, 'MM') AS sales_month,
        SUM(s.amount_sold) AS total_sales
    FROM 
        sh.customers c
    JOIN 
        sh.sales s
    ON 
        c.cust_id = s.cust_id
    GROUP BY 
        c.cust_id, TRUNC(s.time_id, 'MM')
)
ORDER BY 
    cust_id, sales_month;

-- 📈 G. Advanced Analytical Patterns (10 Questions)
-- Compute z-score normalization of customer credit limits
.SELECT 
    cust_id,
    cust_first_name,
    cust_last_name,
    cust_credit_limit,
    ROUND(
        (cust_credit_limit - AVG(cust_credit_limit) OVER ()) /
        STDDEV(cust_credit_limit) OVER (), 2
    ) AS z_score
FROM 
    sh.customers
ORDER BY 
    z_score DESC;

-- Calculate the Gini coefficient of credit limit inequality per country.
WITH ranked_customers AS (
    SELECT
        country_id,
        cust_id,
        cust_credit_limit,
        SUM(cust_credit_limit) OVER (PARTITION BY country_id ORDER BY cust_credit_limit ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_credit,
        COUNT(*) OVER (PARTITION BY country_id) AS num_customers,
        SUM(cust_credit_limit) OVER (PARTITION BY country_id) AS total_credit
    FROM sh.customers
)
SELECT
    country_id,
    ROUND(
        1 - (2 * SUM(cum_credit) / (total_credit * num_customers) - 1 / num_customers), 4
    ) AS gini_coefficient
FROM ranked_customers
GROUP BY country_id, total_credit, num_customers
ORDER BY gini_coefficient DESC;

-- Find customers whose credit limit is above the 75th percentile and below the 90th percentile.
WITH credit_percentiles AS (
    SELECT
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY cust_credit_limit) AS pct_75,
        PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY cust_credit_limit) AS pct_90
    FROM sh.customers
)
SELECT 
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.cust_credit_limit
FROM 
    sh.customers c
CROSS JOIN 
    credit_percentiles p
WHERE 
    c.cust_credit_limit > p.pct_75
    AND c.cust_credit_limit < p.pct_90
ORDER BY 
    c.cust_credit_limit DESC;

-- Use analytical  AS functions to compute the rank difference between two states.
    WITH state_totals AS (
    SELECT 
        cust_state_province,
        SUM(amount_sold) AS total_sales
    FROM sh.customers c
    JOIN sh.sales s ON c.cust_id = s.cust_id
    WHERE cust_state_province IN ('StateA','StateB')
    GROUP BY cust_state_province
),
state_ranks AS (
    SELECT 
        cust_state_province,
        RANK() OVER (ORDER BY total_sales DESC) AS state_rank,
        total_sales
    FROM state_totals
)
SELECT 
    a.cust_state_province AS stateA,
    b.cust_state_province AS stateB,
    ABS(a.state_rank - b.state_rank) AS rank_difference,
    a.total_sales AS stateA_total,
    b.total_sales AS stateB_total
FROM state_ranks a
JOIN state_ranks b
ON a.cust_state_province = 'StateA'
AND b.cust_state_province = 'StateB';

-- Find the median and interquartile range of credit limit per state.
SELECT
    cust_state_province,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cust_credit_limit) AS median_credit,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY cust_credit_limit) -
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY cust_credit_limit) AS interquartile_range
FROM sh.customers
GROUP BY cust_state_province
ORDER BY cust_state_province;


-- Identify outliers in credit limit using IQR method.
WITH stats AS (
    SELECT
        cust_state_province,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY cust_credit_limit) AS Q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY cust_credit_limit) AS Q3
    FROM sh.customers
    GROUP BY cust_state_province
)
SELECT
    c.cust_id,
    c.cust_first_name,
    c.cust_last_name,
    c.cust_state_province,
    c.cust_credit_limit,
    CASE
        WHEN c.cust_credit_limit < (s.Q1 - 1.5 * (s.Q3 - s.Q1)) THEN 'LOW_OUTLIER'
        WHEN c.cust_credit_limit > (s.Q3 + 1.5 * (s.Q3 - s.Q1)) THEN 'HIGH_OUTLIER'
        ELSE 'NORMAL'
    END AS outlier_flag
FROM sh.customers c
JOIN stats s
ON c.cust_state_province = s.cust_state_province
WHERE c.cust_credit_limit < (s.Q1 - 1.5 * (s.Q3 - s.Q1))
   OR c.cust_credit_limit > (s.Q3 + 1.5 * (s.Q3 - s.Q1))
ORDER BY c.cust_state_province, c.cust_credit_limit;

-- Calculate credit limit growth per customer over years (if historical data exists).
WITH customer_yearly AS (
    SELECT
        cust_id,
        cust_first_name,
        cust_last_name,
        EXTRACT(YEAR FROM cust_credit_limit) AS year,
        SUM(cust_credit_limit) AS credit_limit
    FROM sh.customers  -- or SH.CUSTOMERS if historical
    GROUP BY cust_id, cust_first_name, cust_last_name, EXTRACT(YEAR FROM cust_credit_limit)
)
SELECT
    cust_id,
    cust_first_name,
    cust_last_name,
    year,
    credit_limit,
    LAG(credit_limit) OVER (PARTITION BY cust_id ORDER BY year) AS prev_year_credit,
    ROUND(
        100 * (credit_limit - LAG(credit_limit) OVER (PARTITION BY cust_id ORDER BY year)) /
        LAG(credit_limit) OVER (PARTITION BY cust_id ORDER BY year),
        2
    ) AS credit_growth_pct
FROM customer_yearly
ORDER BY cust_id, year;


-- Create a running average of credit limit by customer ID.
SELECT
    cust_id,
    cust_first_name,
    cust_last_name,
    cust_credit_limit,
    ROUND(
        AVG(cust_credit_limit) OVER (
            ORDER BY cust_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS running_avg_credit
FROM sh.customers
ORDER BY cust_id;



-- Compute total cumulative credit per income group sorted by rank.
SELECT
    cust_income_level,
    cust_id,
    cust_first_name,
    cust_last_name,
    cust_credit_limit,
    RANK() OVER (PARTITION BY cust_income_level ORDER BY cust_credit_limit DESC) AS rank_in_group,
    SUM(cust_credit_limit) OVER (
        PARTITION BY cust_income_level
        ORDER BY cust_credit_limit DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_credit
FROM sh.customers
ORDER BY cust_income_level, rank_in_group;

-- Generate a leaderboard view showing top N customers dynamically using analytic functions.
-- Set N as a bind variable or replace :N with a number
VAR N NUMBER;
EXEC :N := 5;  -- example: top 5 customers

WITH customer_sales AS (
    SELECT
        c.cust_id,
        c.cust_first_name,
        c.cust_last_name,
        SUM(s.amount_sold) AS total_sales
    FROM sh.customers c
    JOIN sh.sales s ON c.cust_id = s.cust_id
    GROUP BY c.cust_id, c.cust_first_name, c.cust_last_name
),
ranked_customers AS (
    SELECT
        cust_id,
        cust_first_name,
        cust_last_name,
        total_sales,
        RANK() OVER (ORDER BY total_sales DESC) AS customer_rank
    FROM customer_sales
)
SELECT *
FROM ranked_customers
WHERE customer_rank <= :N
ORDER BY customer_rank;

-- 💼 Bonus: Scenario-Based SQL on SH.CUSTOMERS

-- Display the top 5 customers with the highest credit limit.
-- Find customers having the same income level as the customer with the maximum credit limit.
-- Display customers who have a credit limit higher than the average credit limit of all customers.
-- Rank all customers based on their credit limit in descending order and display rank along with name.
-- Find customers who belong to the top 3 credit limit ranks in each income level.
-- Categorize customers into “Platinum”, “Gold”, and “Standard” tiers based on their credit limit ranges.
-- Display each customer’s credit limit along with the previous and next customer’s limit (using LAG and LEAD).
-- Find customers whose credit limit difference from the previous customer is more than 10,000.
-- Display the highest, lowest, and average credit limit per income level.
-- Find the youngest and oldest customers (based on CUST_YEAR_OF_BIRTH).
-- Display customers who belong to the same city as the customer “David Lee”.
-- For each state, display the top 2 customers by credit limit.
-- Show customers whose names start and end with the same letter.
-- Create a ranking of customers within each country by credit limit.
-- Find customers whose credit limit is below the minimum of their income category.
-- Display the percentage contribution of each customer’s credit limit compared to total credit limit of their country.
-- Split customers into 4 quartiles (Q1–Q4) based on their credit limit using NTILE(4).
-- Display customers whose last name has more than 7 characters and income level is “E: 90,000–109,999”.
-- For each marital status, find the customer with the maximum credit limit.
-- Identify customers whose credit limit equals the department average of their state (using analytical average).