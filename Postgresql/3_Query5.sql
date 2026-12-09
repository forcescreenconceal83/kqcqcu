CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
DECLARE
    total_sum DECIMAL := 0;
BEGIN
    RETURN QUERY
    WITH sorted_offers AS (
        SELECT
            P2PUnitPriceMethod.orderID,
            P2PUnitPriceMethod.unitPrice,
            P2PUnitPriceMethod.volume,
            SUM(P2PUnitPriceMethod.unitPrice * P2PUnitPriceMethod.volume) OVER (ORDER BY P2PUnitPriceMethod.unitPrice) AS running_total
        FROM
            P2PUnitPriceMethod
        JOIN
            P2POrders ON P2PUnitPriceMethod.orderID = P2POrders.orderID
        JOIN
            Orders ON P2POrders.orderID = Orders.orderID
        JOIN
            Markets ON Orders.marketID = Markets.marketID
        WHERE
            Orders.orderType = 'sell' AND P2PUnitPriceMethod.orderStatus = 'open' AND Markets.baseCurrency = currency_id
        ORDER BY
            P2PUnitPriceMethod.unitPrice
    )
    SELECT
        sorted_offers.orderID,
        sorted_offers.unitPrice,
        sorted_offers.volume,
        sorted_offers.unitPrice * sorted_offers.volume AS total_cost
    FROM
        sorted_offers
    WHERE
        sorted_offers.running_total - (sorted_offers.unitPrice * sorted_offers.volume) < target_amount
        AND sorted_offers.running_total >= target_amount;

    -- Add a final row to indicate the partial fulfillment of the last offer if needed
    RETURN QUERY
    SELECT
        sorted_offers.orderID,
        sorted_offers.unitPrice,
        (target_amount - (total_sum - sorted_offers.unitPrice * sorted_offers.volume)) / sorted_offers.unitPrice,
        target_amount - total_sum
    FROM
        sorted_offers
    WHERE
        sorted_offers.running_total >= target_amount
    ORDER BY
        sorted_offers.unitPrice
    LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- Call the function
SELECT * FROM find_min_sell_offers(1, 100000);

-- CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
-- RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
-- DECLARE
--     total_sum DECIMAL := 0;
-- BEGIN
--     RETURN QUERY
--     WITH sorted_offers AS (
--         SELECT
--             P2PUnitPriceMethod.orderID,
--             P2PUnitPriceMethod.unitPrice,
--             P2PUnitPriceMethod.volume,
--             SUM(P2PUnitPriceMethod.unitPrice * P2PUnitPriceMethod.volume) OVER (ORDER BY P2PUnitPriceMethod.unitPrice) AS running_total
--         FROM
--             P2PUnitPriceMethod
--         JOIN
--             P2POrders ON P2PUnitPriceMethod.orderID = P2POrders.orderID
--         JOIN
--             Orders ON P2POrders.orderID = Orders.orderID
--         JOIN
--             Markets ON Orders.marketID = Markets.marketID
--         WHERE
--             Orders.orderType = 'sell' AND P2PUnitPriceMethod.orderStatus = 'open' AND Markets.baseCurrency = currency_id
--         ORDER BY
--             P2PUnitPriceMethod.unitPrice
--     ),
--     filtered_offers AS (
--         SELECT
--             sorted_offers.orderID,
--             sorted_offers.unitPrice,
--             sorted_offers.volume,
--             sorted_offers.unitPrice * sorted_offers.volume AS total_cost,
--             sorted_offers.running_total
--         FROM
--             sorted_offers
--         WHERE
--             sorted_offers.running_total - (sorted_offers.unitPrice * sorted_offers.volume) < target_amount
--             AND sorted_offers.running_total >= target_amount
--     )
--     SELECT
--         filtered_offers.orderID,
--         filtered_offers.unitPrice,
--         filtered_offers.volume,
--         filtered_offers.total_cost
--     FROM
--         filtered_offers;

--     -- Add a final row to indicate the partial fulfillment of the last offer if needed
--     IF EXISTS (SELECT 1 FROM filtered_offers WHERE filtered_offers.running_total >= target_amount AND filtered_offers.running_total - (filtered_offers.unitPrice * filtered_offers.volume) < target_amount) THEN
--         RETURN QUERY
--         SELECT
--             sorted_offers.orderID,
--             sorted_offers.unitPrice,
--             (target_amount - (total_sum - sorted_offers.unitPrice * sorted_offers.volume)) / sorted_offers.unitPrice,
--             target_amount - total_sum
--         FROM
--             sorted_offers
--         WHERE
--             sorted_offers.running_total >= target_amount
--         ORDER BY
--             sorted_offers.unitPrice
--         LIMIT 1;
--     END IF;
-- END;
-- $$ LANGUAGE plpgsql;

-- -- Call the function
-- SELECT * FROM find_min_sell_offers(1, 100000);


-- -- CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
-- -- RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
-- -- DECLARE
-- --     total_sum DECIMAL := 0;
-- -- BEGIN
-- --     RETURN QUERY
-- --     WITH sorted_offers AS (
-- --         SELECT
-- --             p.orderID,
-- --             p.unitPrice,
-- --             p.volume,
-- --             SUM(p.unitPrice * p.volume) OVER (ORDER BY p.unitPrice) AS running_total
-- --         FROM
-- --             P2PUnitPriceMethod p
-- --         JOIN
-- --             P2POrders po ON p.orderID = po.orderID
-- --         JOIN
-- --             Orders o ON po.orderID = o.orderID
-- --         JOIN
-- --             Markets m ON o.marketID = m.marketID
-- --         WHERE
-- --             o.orderType = 'sell' AND p.orderStatus = 'open' AND m.baseCurrency = currency_id
-- --         ORDER BY
-- --             p.unitPrice
-- --     ),
-- --     filtered_offers AS (
-- --         SELECT
-- --             p.orderID,
-- --             p.unitPrice,
-- --             p.volume,
-- --             p.unitPrice * p.volume AS total_cost,
-- --             running_total
-- --         FROM
-- --             sorted_offers p
-- --         WHERE
-- --             running_total - (p.unitPrice * p.volume) < target_amount
-- --             AND running_total >= target_amount
-- --     )
-- --     SELECT
-- --         orderID,
-- --         unitPrice,
-- --         volume,
-- --         total_cost
-- --     FROM
-- --         filtered_offers;

-- --     -- Add a final row to indicate the partial fulfillment of the last offer if needed
-- --     IF EXISTS (SELECT 1 FROM filtered_offers WHERE running_total >= target_amount AND running_total - (unitPrice * volume) < target_amount) THEN
-- --         RETURN QUERY
-- --         SELECT
-- --             p.orderID,
-- --             p.unitPrice,
-- --             (target_amount - (total_sum - p.unitPrice * p.volume)) / p.unitPrice,
-- --             target_amount - total_sum
-- --         FROM
-- --             sorted_offers p
-- --         WHERE
-- --             p.running_total >= target_amount
-- --         ORDER BY
-- --             p.unitPrice
-- --         LIMIT 1;
-- --     END IF;
-- -- END;
-- -- $$ LANGUAGE plpgsql;

-- -- -- Call the function
-- -- SELECT * FROM find_min_sell_offers(1, 100000);


-- -- -- CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
-- -- -- RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
-- -- -- DECLARE
-- -- --     total_sum DECIMAL := 0;
-- -- -- BEGIN
-- -- --     RETURN QUERY
-- -- --     WITH sorted_offers AS (
-- -- --         SELECT
-- -- --             p.orderID,
-- -- --             p.unitPrice,
-- -- --             p.volume,
-- -- --             SUM(p.unitPrice * p.volume) OVER (ORDER BY p.unitPrice) AS running_total
-- -- --         FROM
-- -- --             P2PUnitPriceMethod p
-- -- --         JOIN
-- -- --             P2POrders po ON p.orderID = po.orderID
-- -- --         JOIN
-- -- --             Orders o ON po.orderID = o.orderID
-- -- --         JOIN
-- -- --             Markets m ON o.marketID = m.marketID
-- -- --         WHERE
-- -- --             o.orderType = 'sell' AND p.orderStatus = 'open' AND m.baseCurrency = currency_id
-- -- --         ORDER BY
-- -- --             p.unitPrice
-- -- --     ),
-- -- --     filtered_offers AS (
-- -- --         SELECT
-- -- --             orderID,
-- -- --             unitPrice,
-- -- --             volume,
-- -- --             unitPrice * volume AS total_cost,
-- -- --             running_total
-- -- --         FROM
-- -- --             sorted_offers
-- -- --         WHERE
-- -- --             running_total - (unitPrice * volume) < target_amount
-- -- --             AND running_total >= target_amount
-- -- --     )
-- -- --     SELECT
-- -- --         orderID,
-- -- --         unitPrice,
-- -- --         volume,
-- -- --         total_cost
-- -- --     FROM
-- -- --         filtered_offers;

-- -- --     -- Add a final row to indicate the partial fulfillment of the last offer if needed
-- -- --     IF EXISTS (SELECT 1 FROM filtered_offers WHERE running_total >= target_amount AND running_total - (unitPrice * volume) < target_amount) THEN
-- -- --         RETURN QUERY
-- -- --         SELECT
-- -- --             orderID,
-- -- --             unitPrice,
-- -- --             (target_amount - (total_sum - unitPrice * volume)) / unitPrice,
-- -- --             target_amount - total_sum
-- -- --         FROM
-- -- --             sorted_offers
-- -- --         WHERE
-- -- --             running_total >= target_amount
-- -- --         ORDER BY
-- -- --             unitPrice
-- -- --         LIMIT 1;
-- -- --     END IF;
-- -- -- END;
-- -- -- $$ LANGUAGE plpgsql;

-- -- -- -- Call the function
-- -- -- SELECT * FROM find_min_sell_offers(1, 100000);


-- -- -- -- CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
-- -- -- -- RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
-- -- -- -- DECLARE
-- -- -- --     total_sum DECIMAL := 0;
-- -- -- -- BEGIN
-- -- -- --     RETURN QUERY
-- -- -- --     WITH sorted_offers AS (
-- -- -- --         SELECT
-- -- -- --             p.orderID,
-- -- -- --             p.unitPrice,
-- -- -- --             p.volume,
-- -- -- --             SUM(p.unitPrice * p.volume) OVER (ORDER BY p.unitPrice) AS running_total
-- -- -- --         FROM
-- -- -- --             P2PUnitPriceMethod p
-- -- -- --         JOIN
-- -- -- --             P2POrders po ON p.orderID = po.orderID
-- -- -- --         JOIN
-- -- -- --             Orders o ON po.orderID = o.orderID
-- -- -- --         JOIN
-- -- -- --             Markets m ON o.marketID = m.marketID
-- -- -- --         WHERE
-- -- -- --             o.orderType = 'sell' AND p.orderStatus = 'open' AND m.baseCurrency = currency_id
-- -- -- --         ORDER BY
-- -- -- --             p.unitPrice
-- -- -- --     )
-- -- -- --     SELECT
-- -- -- --         orderID,
-- -- -- --         unitPrice,
-- -- -- --         volume,
-- -- -- --         unitPrice * volume AS total_cost
-- -- -- --     FROM
-- -- -- --         sorted_offers
-- -- -- --     WHERE
-- -- -- --         running_total - (unitPrice * volume) < target_amount
-- -- -- --         AND running_total >= target_amount;

-- -- -- --     -- Add a final row to indicate the partial fulfillment of the last offer if needed
-- -- -- --     IF EXISTS (SELECT 1 FROM sorted_offers WHERE running_total >= target_amount AND running_total - (unitPrice * volume) < target_amount) THEN
-- -- -- --         RETURN QUERY
-- -- -- --         SELECT
-- -- -- --             orderID,
-- -- -- --             unitPrice,
-- -- -- --             (target_amount - (total_sum - unitPrice * volume)) / unitPrice,
-- -- -- --             target_amount - total_sum
-- -- -- --         FROM
-- -- -- --             sorted_offers
-- -- -- --         WHERE
-- -- -- --             running_total >= target_amount
-- -- -- --         ORDER BY
-- -- -- --             unitPrice
-- -- -- --         LIMIT 1;
-- -- -- --     END IF;
-- -- -- -- END;
-- -- -- -- $$ LANGUAGE plpgsql;

-- -- -- -- -- Call the function
-- -- -- -- SELECT * FROM find_min_sell_offers(1, 100000);


-- -- -- -- -- CREATE OR REPLACE FUNCTION find_min_sell_offers(currency_id INT, target_amount DECIMAL)
-- -- -- -- -- RETURNS TABLE(orderID INT, unitPrice DECIMAL, volume DECIMAL, total_cost DECIMAL) AS $$
-- -- -- -- -- DECLARE
-- -- -- -- --     total_sum DECIMAL := 0;
-- -- -- -- -- BEGIN
-- -- -- -- --     RETURN QUERY
-- -- -- -- --     SELECT
-- -- -- -- --         p.orderID,
-- -- -- -- --         p.unitPrice,
-- -- -- -- --         p.volume,
-- -- -- -- --         p.unitPrice * p.volume AS total_cost
-- -- -- -- --     FROM (
-- -- -- -- --         SELECT
-- -- -- -- --             p.orderID,
-- -- -- -- --             p.unitPrice,
-- -- -- -- --             p.volume,
-- -- -- -- --             SUM(p.unitPrice * p.volume) OVER (ORDER BY p.unitPrice) AS running_total
-- -- -- -- --         FROM
-- -- -- -- --             P2PUnitPriceMethod p
-- -- -- -- --         JOIN
-- -- -- -- --             P2POrders po ON p.orderID = po.orderID
-- -- -- -- --         JOIN
-- -- -- -- --             Orders o ON po.orderID = o.orderID
-- -- -- -- --         JOIN
-- -- -- -- --             Markets m ON o.marketID = m.marketID
-- -- -- -- --         WHERE
-- -- -- -- --             o.orderType = 'sell' AND p.orderStatus = 'open' AND m.baseCurrency = currency_id
-- -- -- -- --         ORDER BY
-- -- -- -- --             p.unitPrice
-- -- -- -- --     ) AS sorted_offers
-- -- -- -- --     WHERE
-- -- -- -- --         sorted_offers.running_total - sorted_offers.total_cost < target_amount
-- -- -- -- --         AND sorted_offers.running_total >= target_amount;

-- -- -- -- --     -- Add a final row to indicate the partial fulfillment of the last offer if needed
-- -- -- -- --     IF EXISTS (SELECT 1 FROM sorted_offers WHERE running_total >= target_amount AND running_total - total_cost < target_amount) THEN
-- -- -- -- --         RETURN QUERY
-- -- -- -- --         SELECT
-- -- -- -- --             sorted_offers.orderID,
-- -- -- -- --             sorted_offers.unitPrice,
-- -- -- -- --             (target_amount - (total_sum - sorted_offers.unitPrice * sorted_offers.volume)) / sorted_offers.unitPrice,
-- -- -- -- --             target_amount - total_sum
-- -- -- -- --         FROM
-- -- -- -- --             sorted_offers
-- -- -- -- --         WHERE
-- -- -- -- --             sorted_offers.running_total >= target_amount
-- -- -- -- --         ORDER BY
-- -- -- -- --             sorted_offers.unitPrice
-- -- -- -- --         LIMIT 1;
-- -- -- -- --     END IF;
-- -- -- -- -- END;
-- -- -- -- -- $$ LANGUAGE plpgsql;

-- -- -- -- -- -- Call the function
-- -- -- -- -- SELECT * FROM find_min_sell_offers(1, 100000);