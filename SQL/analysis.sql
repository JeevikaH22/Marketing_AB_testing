CREATE TABLE ab_testing (
	user_id BIGINT PRIMARY KEY,
	test_group VARCHAR (20),
	converted INT,
	total_ads INT,
	most_ads_day VARCHAR (20),
	most_ads_hour INT,
	is_treatment INT,
	day_num INT
) ;



SELECT COUNT(*) AS total_rows,
       SUM(converted) AS total_conversions,
       SUM(is_treatment) AS ad_users
FROM ab_testing;

-- How many users are in the ad group and the psa group, and what share is each?
SELECT test_group, COUNT(*) AS users, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM ab_testing
GROUP BY test_group
ORDER BY test_group;

-- How many users converted and how many did not convert in each group
SELECT test_group, COUNT(*) AS total_users,
SUM(converted) AS converted_users,
COUNT(*) - SUM(converted) AS not_converted_users
FROM ab_testing
GROUP BY test_group
ORDER BY test_group;

--conversion rate of each group
SELECT test_group, COUNT(*) AS total_users,
	SUM(converted) AS converted_users,
	ROUND(100.0 * SUM(converted) / COUNT(*), 3)  AS conversion_rate_pct
FROM ab_testing
GROUP BY test_group
ORDER BY test_group;

-- How much better does the ad convert than the psa (absolute and relative lift)?
WITH rates AS (
    SELECT
        AVG(converted) FILTER (WHERE test_group = 'ad')  AS ad_rate,
        AVG(converted) FILTER (WHERE test_group = 'psa') AS psa_rate
    FROM ab_testing
)
SELECT ROUND(100 * ad_rate::numeric, 3) AS ad_rate_pct,
       ROUND(100 * psa_rate::numeric, 3) AS psa_rate_pct,
       ROUND(100 * (ad_rate - psa_rate)::numeric, 3) AS absolute_lift_pct_points,
       ROUND(100 * ((ad_rate - psa_rate) / psa_rate)::numeric, 2) AS relative_lift_pct
FROM rates;

-- How many ads did users in each group see?
SELECT test_group,
       ROUND(AVG(total_ads), 2) AS avg_ads,
       PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY total_ads) AS median_ads,
       PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY total_ads) AS p95_ads,
       MAX(total_ads) AS max_ads
FROM ab_testing
GROUP BY test_group
ORDER BY test_group;

-- How does conversion rate change with the number of ads seen, by group?
WITH binned AS (
    SELECT *,
           CASE
               WHEN total_ads BETWEEN 1  AND 5   THEN '1. 1-5 ads'
               WHEN total_ads BETWEEN 6  AND 20  THEN '2. 6-20 ads'
               WHEN total_ads BETWEEN 21 AND 50  THEN '3. 21-50 ads'
               WHEN total_ads BETWEEN 51 AND 100 THEN '4. 51-100 ads'
               ELSE '5. 100+ ads'
           END AS ads_bin
    FROM ab_testing
)
SELECT ads_bin,
       test_group,
       COUNT(*)  AS users,
       SUM(converted) AS converted_users,
       ROUND(100.0 * SUM(converted) / COUNT(*), 3) AS conversion_rate_pct
FROM binned
GROUP BY ads_bin, test_group
ORDER BY ads_bin, test_group;

-- What is the ad-vs-psa lift inside each ad exposure bin?
WITH binned AS (
    SELECT *,
           CASE
               WHEN total_ads BETWEEN 1  AND 5   THEN '1. 1-5 ads'
               WHEN total_ads BETWEEN 6  AND 20  THEN '2. 6-20 ads'
               WHEN total_ads BETWEEN 21 AND 50  THEN '3. 21-50 ads'
               WHEN total_ads BETWEEN 51 AND 100 THEN '4. 51-100 ads'
               ELSE '5. 100+ ads'
           END AS ads_bin
    FROM ab_testing
)
SELECT ads_bin,
       COUNT(*) FILTER (WHERE test_group = 'ad')  AS ad_users,
       COUNT(*) FILTER (WHERE test_group = 'psa') AS psa_users,
       ROUND(100 * AVG(converted) FILTER (WHERE test_group = 'ad')::numeric,  3) AS ad_rate_pct,
       ROUND(100 * AVG(converted) FILTER (WHERE test_group = 'psa')::numeric, 3) AS psa_rate_pct,
       ROUND(100 * (AVG(converted) FILTER (WHERE test_group = 'ad')
                  - AVG(converted) FILTER (WHERE test_group = 'psa'))::numeric, 3) AS lift_pct_points
FROM binned
GROUP BY ads_bin
ORDER BY ads_bin;



-- Time analysis

--DAY,WEEK
-- conversion rate for each day of the week, by group
SELECT day_num,
       most_ads_day,
       test_group,
       COUNT(*) AS users,
       SUM(converted) AS converted_users,
       ROUND(100.0 * SUM(converted) / COUNT(*), 3) AS conversion_rate_pct
FROM ab_testing
GROUP BY day_num, most_ads_day, test_group
ORDER BY day_num, test_group;

--On which day does the ad beat the psa by the most?
SELECT day_num,
       most_ads_day,
       ROUND(100 * AVG(converted) FILTER (WHERE test_group = 'ad')::numeric,  3) AS ad_rate_pct,
       ROUND(100 * AVG(converted) FILTER (WHERE test_group = 'psa')::numeric, 3) AS psa_rate_pct,
       ROUND(100 * (AVG(converted) FILTER (WHERE test_group = 'ad')
                  - AVG(converted) FILTER (WHERE test_group = 'psa'))::numeric, 3) AS lift_pct_points
FROM ab_testing
GROUP BY day_num, most_ads_day
ORDER BY lift_pct_points DESC;

-- HOUR
-- What is the conversion rate for each hour, by group?
SELECT most_ads_hour,
       test_group,
       COUNT(*) AS users,
       SUM(converted) AS converted_users,
       ROUND(100.0 * SUM(converted) / COUNT(*), 3) AS conversion_rate_pct
FROM ab_testing
GROUP BY most_ads_hour, test_group
ORDER BY most_ads_hour, test_group;

-- How does conversion differ across parts of the day (night, morning, afternoon, evening)?
WITH parts AS (
    SELECT *,
           CASE
               WHEN most_ads_hour BETWEEN 0  AND 5  THEN '1. Night (0-5)'
               WHEN most_ads_hour BETWEEN 6  AND 11 THEN '2. Morning (6-11)'
               WHEN most_ads_hour BETWEEN 12 AND 17 THEN '3. Afternoon (12-17)'
               ELSE '4. Evening (18-23)'
           END AS day_part
    FROM ab_testing
)
SELECT day_part,
       test_group,
       COUNT(*) AS users,
       SUM(converted) AS converted_users,
       ROUND(100.0 * SUM(converted) / COUNT(*), 3) AS conversion_rate_pct
FROM parts
GROUP BY day_part, test_group
ORDER BY day_part, test_group;