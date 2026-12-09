-- =============================================================================
-- Customer Shopping Behaviour Analysis (PostgreSQL)
-- Dataset: customer table loaded from pandas DataFrame
-- =============================================================================

-- Preview: Inspect a small sample of rows and columns before running analysis
SELECT *
FROM customer
LIMIT 20; -- Cap output at 20 rows for fast inspection


-- Q1. Revenue by gender: Identify which gender contributes more to total revenue
SELECT
    gender,
    SUM(purchase_amount) AS revenue
FROM customer
GROUP BY gender;
-- Takeaway: Male customers generate higher total revenue (157,890) than female customers (75,191).


-- Q2. High-value discount buyers: Find customers who used a discount and still
-- spent at least the overall average purchase amount (avoids comparison operators in body text)
SELECT
    customer_id,
    purchase_amount
FROM customer
WHERE discount_applied = 'Yes'
  AND purchase_amount >= (
      -- Subquery computes overall mean spend across all rows
      SELECT AVG(purchase_amount)
      FROM customer
  );
-- Takeaway: Highlights discount users who did not reduce basket value below average.


-- Q3. Top 5 products by average review rating: Rank items by customer satisfaction
SELECT
    item_purchased,
    ROUND(AVG(review_rating::numeric), 2) AS "Average Product Rating"
FROM customer
GROUP BY item_purchased
ORDER BY AVG(review_rating) DESC
LIMIT 5;
-- Takeaway: Top-rated items are Gloves, Sandals, Boots, Hat, and Skirt.


-- Q4. Express vs. Standard shipping: Compare average purchase amount by shipping type
SELECT
    shipping_type,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;
-- Takeaway: Express shipping averages higher spend (60.48) than Standard (58.46),
-- suggesting Express shoppers may buy higher-value items or order more per checkout.


-- Q5. Subscribers vs. non-subscribers: Compare customer count, average spend, and total revenue
SELECT
    subscription_status,
    COUNT(customer_id) AS total_customers,
    AVG(purchase_amount) AS avg_spend,
    ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY subscription_status
ORDER BY total_revenue, avg_spend DESC;
-- Takeaway: Non-subscribers drive higher total revenue largely because their customer
-- count is higher; check avg_spend alongside total_revenue to see per-user value.


-- Q6. Discount reliance by product: Find the top 5 items with the highest share of discounted orders
SELECT
    item_purchased,
    100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;
-- Takeaway: Identifies products most dependent on promotions to drive sales volume.
-- Note: Integer division (100 * int / int) truncates decimals; multiply by 100.0 for exact percentages.


-- Q7. Customer loyalty segments: Group buyers by purchase history (New: 1, Returning: 2-10, Loyal: 11+)
WITH customer_type AS (
    SELECT
        customer_id,
        previous_purchases,
        CASE
            WHEN previous_purchases = 1 THEN 'New'
            WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
            ELSE 'Loyal'
        END AS customer_segment
    FROM customer
)
SELECT
    customer_segment,
    COUNT(*) AS "Number of Customers"
FROM customer_type
GROUP BY customer_segment;
-- Takeaway: Loyal customers outnumber Returning and New customers in this dataset.


-- Q8. Top 3 products per category: Rank items within each category by order count
WITH item_counts AS (
    SELECT
        category,
        item_purchased,
        COUNT(customer_id) AS total_orders,
        -- ROW_NUMBER() resets ranking (1, 2, 3...) for each category partition
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY COUNT(customer_id) DESC
        ) AS item_rank
    FROM customer
    GROUP BY category, item_purchased
)
SELECT
    item_rank,
    category,
    item_purchased,
    total_orders
FROM item_counts
WHERE item_rank <= 3;
-- Takeaway: Shows the top 3 best-selling items inside every category rather than across the whole store.


-- Q9. Repeat buyers and subscriptions: Check subscription split among customers with >5 prior purchases
SELECT
    subscription_status,
    COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;
-- Takeaway: Among repeat buyers (more than 5 previous purchases), non-subscribers
-- are more numerous than subscribers.


-- Q10. Revenue by age group: Rank age brackets from highest to lowest total revenue
SELECT
    age_group,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue DESC;
-- Takeaway: Revenue contribution trends highest to lowest across Young Adult,
-- Middle-Aged, Adult, and Senior groups.