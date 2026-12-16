/*2.1*/

--  What categories of tech products does Magist have?


select product_category_name_english as tech_product from product_category_name_translation
WHERE product_category_name_english IN (
    'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony','watches_gifts'
);




-- * How many products of these tech categories have been sold (within the time window of the database snapshot)? 
-- What percentage does that represent from the overall number of products sold?

-- ella product um venum ethula oru order ku neeriya product iruku athan count star--

select count(*)  as all_categories
FROM orders AS o
INNER JOIN order_items AS oi
ON oi.order_id = o.order_id
where o.order_status IN ('delivered', 'shipped', 'approved', 'processing');
-- result all ku 111742--

SELECT
COUNT(*) total_tech_sold
FROM orders AS o
INNER JOIN order_items AS oi
ON oi.order_id = o.order_id
INNER JOIN products AS p
ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony','watches_gifts'
) AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
;

-- result tech ku 23051--

-- percentage--tech /all *100

select
(SELECT
COUNT(*) as total_tech_sold
FROM orders AS o
INNER JOIN order_items AS oi
ON oi.order_id = o.order_id
INNER JOIN products AS p
ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
ON pcnt.product_category_name = p.product_category_name
WHERE pcnt.product_category_name_english IN (
'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony','watches_gifts'
) AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing'))
/
(select count(*)  as all_categories
FROM orders AS o
INNER JOIN order_items AS oi
ON oi.order_id = o.order_id
where o.order_status IN ('delivered', 'shipped', 'approved', 'processing'))
* 100 as percentage_sales_tech;






-- * What’s the average price of the products being sold?


SELECT 
	ROUND(AVG(oi.price), 2) AS price_avg
FROM order_items oi 
	INNER JOIN orders o ON oi.order_id = o.order_id 
		AND order_status IN ('delivered', 'shipped', 'approved', 'processing');


-- tech product average price checking


SELECT 
	ROUND(AVG(oi.price), 2) AS price_avg
FROM orders AS o
INNER JOIN order_items AS oi
ON oi.order_id = o.order_id
INNER JOIN products AS p
ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation AS pcnt
ON pcnt.product_category_name = p.product_category_name
	WHERE pcnt.product_category_name_english IN (
'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony','watches_gifts'
) AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing');
        
        -- result: 132.95 --
        
-- * Are expensive tech products popular? *--

SELECT
COUNT(*) AS expensive_tech_sales
FROM
orders AS o
INNER JOIN
order_items AS oi ON oi.order_id = o.order_id
INNER JOIN
products AS p ON p.product_id = oi.product_id
INNER JOIN
product_category_name_translation AS pcnt ON pcnt.product_category_name = p.product_category_name
WHERE
pcnt.product_category_name_english IN ('audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony','watches_gifts'
) AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
        AND oi.price > 540;

-- 540 because average price of eniac --

-- 2.2. In relation to the sellers:
-- * How many months of data are included in the magist database?

SELECT 
	
	DATE_FORMAT(MIN(order_purchase_timestamp), '%d-%b-%Y') AS earliest, 
    DATE_FORMAT(MAX(order_purchase_timestamp), '%d-%b-%Y') AS latest, 
    TIMESTAMPDIFF(MONTH, MIN(order_purchase_timestamp), MAX(order_purchase_timestamp)) AS difference 
FROM orders;

select count(distinct date_format(order_purchase_timestamp,'%y-%m')) as total_months from orders;


-- * How many sellers are there? How many Tech sellers are there? What percentage of overall sellers are Tech sellers?

select count(distinct seller_id )  as all_seller
from order_items;

-- result all seller  3095--

select count(distinct seller_id)  as tech_sellers
from order_items oi
join  products p
on oi.product_id = p.product_id
join product_category_name_translation pct
on p.product_category_name = pct.product_category_name
WHERE pct.product_category_name_english IN (
    'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image','watches_gifts',
    'telephony'
);
-- result tech seller = 554 --

-- percentage--

select
(select count(distinct seller_id)  as tech_sellers
from order_items oi
join  products p
on oi.product_id = p.product_id
join product_category_name_translation pct
on p.product_category_name = pct.product_category_name
WHERE pct.product_category_name_english IN (
    'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image','watches_gifts',
    'telephony'
))
/
(select count(distinct seller_id ) as all_seller 
from order_items) * 100 as tech_seller_percentage;


-- * What is the total amount earned by all sellers? What is the total amount earned by all Tech sellers?


SELECT
    (SELECT
        SUM(oi.price)
     FROM order_items oi
     INNER JOIN orders o
        ON oi.order_id = o.order_id
     WHERE o.order_status IN (
        'delivered',
        'shipped',
        'approved',
        'processing'
     )
    ) AS total_sales_all_sellers,

    SUM(oi.price) AS total_tech_product_sales

FROM order_items oi

INNER JOIN orders o
    ON oi.order_id = o.order_id

INNER JOIN products p
    ON p.product_id = oi.product_id

INNER JOIN product_category_name_translation pcnt
    ON pcnt.product_category_name = p.product_category_name

WHERE pcnt.product_category_name_english IN (
    'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony',
    'watches_gifts'
)

AND o.order_status IN (
    'delivered',
    'shipped',
    'approved',
    'processing'
);



-- * Can you work out the average monthly income of all sellers? Can you work out the average monthly income of Tech sellers?


SELECT
ROUND(
(SELECT SUM(price) FROM order_items) /
(
(SELECT TIMESTAMPDIFF(
MONTH,
MIN(order_purchase_timestamp),
MAX(order_purchase_timestamp)
) + 1 FROM orders)
*
(SELECT COUNT(DISTINCT seller_id) FROM sellers)
),
2
) AS avg_monthly_income_per_seller_all,
ROUND(
SUM(oi.price) /
(
(SELECT TIMESTAMPDIFF(
MONTH,
MIN(order_purchase_timestamp),
MAX(order_purchase_timestamp)
) + 1 FROM orders)
*
COUNT(DISTINCT oi.seller_id)
),
2
) AS avg_monthly_income_per_tech_seller
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN product_category_name_translation pct
ON p.product_category_name = pct.product_category_name
WHERE pct.product_category_name_english IN (
'audio', 'cine_photo', 'computers', 'computers_accessories',
'consoles_games', 'electronics', 'fixed_telephony', 'pc_gamer',
'tablets_printing_image', 'telephony'
);



-- 2.3. In relation to the delivery time:


-- * What’s the average time between the order being placed and the product being delivered?

SELECT 
    TIMESTAMPDIFF(HOUR,
        order_purchase_timestamp,
        order_delivered_customer_date)
FROM
    orders; -- (order being placed and product being delivered)
    
  
    -- avg time venum na

SELECT 
    avg(TIMESTAMPDIFF(HOUR,
        order_purchase_timestamp,
        order_delivered_customer_date)) as average_time
FROM
    orders;

-- avg time oda nama status check pananum status delivered na mattum than atha calculate pana mudiyum

SELECT 
    AVG(TIMESTAMPDIFF(HOUR,
        order_purchase_timestamp,
        order_delivered_customer_date)) AS average_time
FROM
    orders
WHERE
    order_status = 'delivered'
        AND order_approved_at IS NOT NULL
        AND order_delivered_customer_date IS NOT NULL;
        
        
        -- if i want average date
        
        SELECT 
    AVG(datediff(order_delivered_customer_date,order_purchase_timestamp)
        ) AS average_days
FROM
    orders
WHERE
    order_status = 'delivered'
        AND order_approved_at IS NOT NULL
        AND order_delivered_customer_date IS NOT NULL;

-- * How many orders are delivered on time vs orders delivered with a delay?

SELECT
CASE
WHEN order_delivered_customer_date
<= order_estimated_delivery_date
THEN 'On time'
ELSE 'Delayed'
END AS delivery_result,
COUNT(*) AS orders_count
FROM orders
where order_status = 'delivered'
GROUP BY delivery_result
ORDER BY delivery_result;

-- * Is there any pattern for delayed orders, e.g. big products being delayed more often?

-- price analysis--

SELECT
CASE
WHEN order_delivered_customer_date
<= order_estimated_delivery_date
THEN 'On time'
ELSE 'Delayed'
END AS delivery_result,
COUNT(*) AS orders_count,min(price)as minimum_price,max(price) as maximum_price,avg(price) as average_price
FROM orders as o
join order_items as oi
on o.order_id = oi.order_id 
where order_status = 'delivered'
GROUP BY delivery_result
ORDER BY delivery_result;


-- category analysis

SELECT
CASE
WHEN order_delivered_customer_date
<= order_estimated_delivery_date
THEN 'On time'
ELSE 'Delayed'
END AS delivery_result,
COUNT(*) AS orders_count,pct.product_category_name_english
FROM orders as o
join order_items as oi
on o.order_id = oi.order_id
join  products p
on oi.product_id = p.product_id
join product_category_name_translation pct
on p.product_category_name = pct.product_category_name
WHERE pct.product_category_name_english IN (
    'audio',
    'cine_photo',
    'computers',
    'computers_accessories',
    'consoles_games',
    'electronics',
    'fixed_telephony',
    'pc_gamer',
    'tablets_printing_image',
    'telephony'
) and order_status = 'delivered'
GROUP BY delivery_result,pct.product_category_name_english
ORDER BY pct.product_category_name_english,delivery_result;

-- based on 


select * from order_reviews;
-- What is the average customer review score?

SELECT
    ROUND(AVG(review_score), 2) AS average_review_score
FROM order_reviews;

-- How many positive and negative reviews are there?

SELECT
    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS review_category,
    COUNT(*) AS total_reviews
FROM order_reviews
GROUP BY review_category;



-- Do delayed orders receive lower review scores?


SELECT
    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
        THEN 'Delayed'
        ELSE 'On Time'
    END AS delivery_status,

    ROUND(AVG(r.review_score), 2) AS average_review_score,

    COUNT(*) AS total_reviews

FROM orders o

JOIN order_reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL

GROUP BY delivery_status;


-- What percentage of customers give positive and negative reviews?

SELECT
    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS review_category,

    COUNT(*) AS total_reviews,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM order_reviews),
        2
    ) AS percentage

FROM order_reviews
GROUP BY review_category;
