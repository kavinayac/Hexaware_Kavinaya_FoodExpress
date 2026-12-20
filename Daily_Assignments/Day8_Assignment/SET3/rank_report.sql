USE RetailInventoryDB;


SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_quantity,
    (
        SELECT AVG(p2.stock_quantity)
        FROM products p2
        WHERE p2.category_id = p.category_id
    ) AS category_average_stock
FROM products p
JOIN categories c ON c.category_id = p.category_id
WHERE p.stock_quantity < (
    SELECT AVG(p3.stock_quantity)
    FROM products p3
    WHERE p3.category_id = p.category_id
)
ORDER BY c.category_name, p.stock_quantity;


SELECT
    category_name,
    product_id,
    product_name,
    total_units_sold,
    ROW_NUMBER() OVER (
        PARTITION BY category_id
        ORDER BY total_units_sold DESC, product_id
    ) AS sales_position
FROM (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        COALESCE(SUM(ol.quantity), 0) AS total_units_sold
    FROM categories c
    JOIN products p ON p.category_id = c.category_id
    LEFT JOIN order_lines ol ON ol.product_id = p.product_id
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
) AS product_sales
;

WITH product_sales AS (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        COALESCE(SUM(ol.quantity), 0) AS total_units_sold
    FROM categories c
    JOIN products p ON p.category_id = c.category_id
    LEFT JOIN order_lines ol ON ol.product_id = p.product_id
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        category_id,
        category_name,
        product_id,
        product_name,
        total_units_sold,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY total_units_sold DESC, product_id
        ) AS sales_position
    FROM product_sales
)
SELECT
    category_name,
    product_id,
    product_name,
    total_units_sold,
    sales_position
FROM ranked_products
WHERE sales_position <= 3
ORDER BY category_id, sales_position;

WITH monthly_product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(ol.quantity) AS units_sold,
        SUM(ol.line_total) AS monthly_revenue
    FROM order_lines ol
    JOIN orders o ON o.order_id = ol.order_id
    JOIN products p ON p.product_id = ol.product_id
    WHERE o.order_status = 'CONFIRMED'
    GROUP BY
        p.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m')
),
sales_movement AS (
    SELECT
        product_id,
        product_name,
        sales_month,
        units_sold,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            PARTITION BY product_id
            ORDER BY sales_month
        ) AS previous_month_revenue,
        LEAD(monthly_revenue) OVER (
            PARTITION BY product_id
            ORDER BY sales_month
        ) AS next_month_revenue
    FROM monthly_product_sales
)
SELECT
    product_id,
    product_name,
    sales_month,
    units_sold,
    monthly_revenue,
    previous_month_revenue,
    monthly_revenue - previous_month_revenue AS change_from_previous_month,
    next_month_revenue
FROM sales_movement
ORDER BY product_id, sales_month;
