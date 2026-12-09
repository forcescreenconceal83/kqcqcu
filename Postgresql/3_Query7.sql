CREATE OR REPLACE FUNCTION calculate_avg_price(currency_id INT, volume_needed DECIMAL)
RETURNS TABLE(
    orderID INT,
    unitPrice DECIMAL,
    volume DECIMAL,
    total_cost DECIMAL,
    avg_price DECIMAL,
    is_otc_cheaper BOOLEAN,
    is_volume_sufficient BOOLEAN
) AS $$
DECLARE
    total_volume DECIMAL := 0;
    total_cost DECIMAL := 0;
    otc_price DECIMAL;
BEGIN
    -- Step 1: Get OTC price for the given currency
    SELECT otc.unitPrice INTO otc_price
    FROM OTCOrders otc
    JOIN Orders ord ON otc.orderID = ord.orderID
    JOIN Markets mkt ON ord.marketID = mkt.marketID
    WHERE mkt.baseCurrency = currency_id
    LIMIT 1;

    -- Step 2: Calculate average price from P2P market
    RETURN QUERY
    WITH sorted_offers AS (
        SELECT
            pupm.orderID,
            pupm.unitPrice,
            pupm.volume,
            SUM(pupm.volume) OVER (ORDER BY pupm.unitPrice) AS running_volume,
            SUM(pupm.unitPrice * pupm.volume) OVER (ORDER BY pupm.unitPrice) AS running_total
        FROM
            P2PUnitPriceMethod pupm
        JOIN P2POrders p2po ON pupm.orderID = p2po.orderID
        JOIN Orders ord ON p2po.orderID = ord.orderID
        JOIN Markets mkt ON ord.marketID = mkt.marketID
        WHERE
            ord.orderType = 'sell' AND pupm.orderStatus = 'open' AND mkt.baseCurrency = currency_id
        ORDER BY
            pupm.unitPrice
    )
    SELECT
        sorted_offers.orderID,
        sorted_offers.unitPrice,
        sorted_offers.volume,
        sorted_offers.unitPrice * sorted_offers.volume AS total_cost,
        (CASE
            WHEN sorted_offers.running_volume >= volume_needed THEN sorted_offers.running_total / volume_needed
            ELSE NULL
        END) AS avg_price,
        (CASE
            WHEN (sorted_offers.running_total / volume_needed) > otc_price THEN TRUE
            ELSE FALSE
        END) AS is_otc_cheaper,
        (CASE
            WHEN sorted_offers.running_volume >= volume_needed THEN TRUE
            ELSE FALSE
        END) AS is_volume_sufficient
    FROM
        sorted_offers
    WHERE
        sorted_offers.running_volume - sorted_offers.volume < volume_needed
        AND sorted_offers.running_volume >= volume_needed
    LIMIT 1;

    -- If volume is not sufficient, return NULL values
    IF NOT FOUND THEN
        RETURN QUERY
        SELECT
            NULL::INT AS orderID,
            NULL::DECIMAL AS unitPrice,
            NULL::DECIMAL AS volume,
            NULL::DECIMAL AS total_cost,
            NULL::DECIMAL AS avg_price,
            FALSE AS is_otc_cheaper,
            FALSE AS is_volume_sufficient;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Call the function for a specific currency and volume
SELECT * FROM calculate_avg_price(1, 1000);