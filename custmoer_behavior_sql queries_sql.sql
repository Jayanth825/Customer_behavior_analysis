
SELECT *
FROM public.customer_shopping_behavior
LIMIT 10;
SELECT
    "Gender",
    SUM("Purchase Amount (USD)") AS revenue
FROM public.customer_shopping_behavior
GROUP BY "Gender"

SELECT
    "Customer ID",
    "Purchase Amount (USD)"
FROM public.customer_shopping_behavior
WHERE "Discount Applied" = 'Yes'
AND "Purchase Amount (USD)" >= (
    SELECT AVG("Purchase Amount (USD)")
    FROM public.customer_shopping_behavior
);
--Compare average shipping amount between standard and Express shipping
SELECT
    "Shipping Type",
    ROUND(AVG("Purchase Amount (USD)"), 2) AS avg_purchase_amount
FROM public.customer_shopping_behavior
WHERE "Shipping Type" IN ('Standard', 'Express')
GROUP BY "Shipping Type";

--Do subscribed customers spend more?Compare average spend and total revenue between subscribers and non-subscribers.
SELECT
    "Subscription Status",
    COUNT("Customer ID") AS total_customers,
    ROUND(AVG("Purchase Amount (USD)"), 2) AS avg_spend,
    ROUND(SUM("Purchase Amount (USD)"), 2) AS total_amount
FROM public.customer_shopping_behavior
GROUP BY "Subscription Status";

--which 5 products have highest percentage of purchases with discount applied
SELECT
    "Item Purchased",
    COUNT(*) AS total_purchases,
    COUNT(*) FILTER (
        WHERE "Discount Applied" = 'Yes'
    ) AS discounted_purchases,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE "Discount Applied" = 'Yes'
        ) / COUNT(*), 2
    ) AS discount_percentage
FROM public.customer_shopping_behavior
GROUP BY "Item Purchased"
ORDER BY discount_percentage DESC
LIMIT 5;
--segment customers into new, returning, loyal, based on their total no of previous purchases, and show count of each segment.
SELECT
    CASE
        WHEN "Previous Purchases" <= 1 THEN 'New'
        WHEN "Previous Purchases" BETWEEN 2 AND 5 THEN 'Returning'
        ELSE 'Loyal'
    END AS customer_segment,
    COUNT(*) AS total_customers
FROM public.customer_shopping_behavior
GROUP BY customer_segment
ORDER BY total_customers DESC;
--Top 3 most purchased products within each category
WITH product_sales AS (
    SELECT
        "Category",
        "Item Purchased",
        COUNT(*) AS total_purchases
    FROM public.customer_shopping_behavior
    GROUP BY "Category", "Item Purchased"
),
ranked_products AS (
    SELECT
        "Category",
        "Item Purchased",
        total_purchases,
        RANK() OVER (
            PARTITION BY "Category"
            ORDER BY total_purchases DESC
        ) AS product_rank
    FROM product_sales
)
SELECT
    "Category",
    "Item Purchased",
    total_purchases,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY "Category", product_rank;
--customers who are repeat buyers(more than 5 purchased iteams ) are likely to subuscribe
SELECT
    CASE
        WHEN "Previous Purchases" > 5 THEN 'Repeat Buyers'
        ELSE 'Other Customers'
    END AS customer_type,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE "Subscription Status" = 'Yes'
    ) AS subscribed_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE "Subscription Status" = 'Yes'
        ) / COUNT(*), 2
    ) AS subscription_percentage

FROM public.customer_shopping_behavior
GROUP BY customer_type
ORDER BY subscription_percentage DESC;
--Revenue contribution of each age group
SELECT
    CASE
        WHEN "Age" BETWEEN 18 AND 25 THEN '18-25'
        WHEN "Age" BETWEEN 26 AND 35 THEN '26-35'
        WHEN "Age" BETWEEN 36 AND 45 THEN '36-45'
        WHEN "Age" BETWEEN 46 AND 55 THEN '46-55'
        ELSE '56+'
    END AS age_group,

    ROUND(
        SUM("Purchase Amount (USD)") * 100.0 /
        (SELECT SUM("Purchase Amount (USD)")
         FROM public.customer_shopping_behavior),
        2
    ) AS revenue_contribution_percentage

FROM public.customer_shopping_behavior
GROUP BY age_group
ORDER BY revenue_contribution_percentage DESC;