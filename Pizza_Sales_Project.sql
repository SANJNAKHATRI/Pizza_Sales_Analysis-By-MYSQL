-- Retrieve the total number of orders placed.
SELECT
    COUNT(order_date) AS total_orders
FROM
    ORDERS;

-- Calculate the total revenue generated from pizza sales.
-- SELECT
-- --     ROUND(SUM(Order_details.Quantity * pizzas.price),
-- --             2) AS total_sales
-- -- FROM
-- --     order_details
-- --         JOIN
-- --     Pizzas ON Pizzas.Pizza_id = order_details.Pizza_id
-- --     
--   Identify the highest-priced pizza.
--     
    SELECT Pizza_types.name, pizzas.price
    from pizza_types JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
    order by pizzas.price DESC;
    
--     Identify the most common pizza size ordered.
SELECT 
    Pizzas.size,
    COUNT(order_details.order_details_id) AS Order_count
FROM
    Pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY Order_count DESC;

-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS total_order_quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY total_order_quantity DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.Category
ORDER BY quantity DESC;

-- Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(order_time) AS hours, COUNT(order_id)
FROM
    Orders
GROUP BY HOUR(order_time);

-- Join relevant tables to find the category-wise distribution of pizzas.
SELECT 
    Category, COUNT(name)
FROM
    Pizza_types
GROUP BY category;

-- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT 
    ROUND(AVG(Quantity), 0)
FROM
    (SELECT 
        Orders.order_date, SUM(order_details.Quantity) AS Quantity
    FROM
        orders
    JOIN Order_details ON order_details.order_id = orders.order_id
    GROUP BY orders.order_date) AS Order_Quantity;

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT 
    Pizza_types.name,
    SUM(order_details.quantity * pizzas.price) AS REVENUE
FROM
    Pizza_types
        JOIN
    Pizzas ON Pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY Pizza_types.name
ORDER BY REVENUE DESC
LIMIT 3;

-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    Pizza_typeS.category,
    (SUM(order_details.quantity * pizzas.price) / (SELECT 
            ROUND(SUM(Order_details.Quantity * pizzas.price),
                        2) AS total_sales
        FROM
            order_details
                JOIN
            Pizzas ON Pizzas.Pizza_id = order_details.Pizza_id)) * 100 AS RREVENUE
FROM
    Pizza_types
        JOIN
    PIZZAS ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY Pizza_typeS.category
ORDER BY RREVENUE DESC;

-- Analyze the cumulative revenue generated over time.
SELECT order_date,
SUM(REVENUE) OVER (order by order_date) AS cumulative
FROM
(SELECT Orders.order_date,
SUM(order_details.Quantity * pizzas.price) AS REVENUE
FROM order_details JOIN Pizzas
ON order_details.pizza_id = pizzas.pizza_id
JOIN orders
ON orders.order_id = order_details.order_id
Group BY Orders.order_date) AS Sales;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
SELECT name, revenue FROM
(select category, name, revenue,
rank() over(partition by category order by revenue desc) as rn
from (
    select pizza_types.category, pizza_types.name,
    sum((order_details.quantity) * pizzas.price) as revenue
    from pizza_types join pizzas
    on pizza_types.pizza_type_id = pizzas.pizza_type_id
    join order_details
    on order_details.pizza_id = pizzas.pizza_id
    group by pizza_types.category, pizza_types.name
) as a) AS b
WHERE rn <=3; 
