create database customer_segmentation_marketing_analysis;
select * from customer_segmentation_marketing_analysis limit 10;
describe customer_segmentation_marketing_analysis;
Select count(*) as total_rows
from customer_segmentation_marketing_analysis;
ALTER TABLE customer_segmentation_marketing_analysis
RENAME TO customer_rfm;
CREATE TABLE customer_rfm_scores AS
SELECT
    customer_id,
    monetary_purchase_amt,
    frequency_purchase,
    recency_of_purchase,
    -- R: smaller recency = better, so reverse the scoring
    6 - NTILE(5) OVER (ORDER BY recency_of_purchase) AS R_score,
    -- F: higher frequency = better
    NTILE(5) OVER (ORDER BY frequency_purchase) AS F_score,
    -- M: higher spending = better
    NTILE(5) OVER (ORDER BY monetary_purchase_amt) AS M_score
FROM customer_rfm;
CREATE TABLE customer_segments AS
SELECT
    *,
    CONCAT(R_score, F_score, M_score) AS RFM_score,
    CASE
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 THEN 'Champions'
        WHEN R_score >= 4 AND F_score >= 3 THEN 'Loyal Customers'
        WHEN R_score <= 2 AND F_score <= 2 THEN 'At-Risk / Lost'
        ELSE 'Regular Customers'
    END AS segment
FROM customer_rfm_scores;
SELECT * FROM customer_segments LIMIT 10;
SELECT 
    segment,
    COUNT(*) AS customer_count
FROM customer_segments
GROUP BY segment
ORDER BY customer_count DESC;
SELECT
    segment,
    ROUND(SUM(monetary_purchase_amt), 2) AS total_revenue,
    ROUND(AVG(monetary_purchase_amt), 2) AS avg_revenue_per_customer
FROM customer_segments
GROUP BY segment
ORDER BY total_revenue DESC;
SELECT
    segment,
    ROUND(AVG(recency_of_purchase), 2) AS avg_recency,
    ROUND(AVG(frequency_purchase), 2) AS avg_frequency
FROM customer_segments
GROUP BY segment
ORDER BY avg_recency;  -- lower = more recent
