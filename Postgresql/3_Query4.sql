WITH RankedBuyOrders AS (
    SELECT
        p.unitPrice,
        p.volume,
        p.orderID,
        ROW_NUMBER() OVER (PARTITION BY o.marketID ORDER BY p.unitPrice DESC) AS rank
    FROM
        P2PUnitPriceMethod p
    JOIN
        P2POrders po ON p.orderID = po.orderID
    JOIN
        Orders o ON po.orderID = o.orderID
    WHERE
        o.orderType = 'buy' AND p.orderStatus = 'open'
),
RankedSellOrders AS (
    SELECT
        p.unitPrice,
        p.volume,
        p.orderID,
        ROW_NUMBER() OVER (PARTITION BY o.marketID ORDER BY p.unitPrice ASC) AS rank
    FROM
        P2PUnitPriceMethod p
    JOIN
        P2POrders po ON p.orderID = po.orderID
    JOIN
        Orders o ON po.orderID = o.orderID
    WHERE
        o.orderType = 'sell' AND p.orderStatus = 'open'
)
SELECT
    m.marketName,
    c.currencyName AS baseCurrency,
    'buy' AS orderType,
    rbo.unitPrice,
    rbo.volume
FROM
    RankedBuyOrders rbo
JOIN
    Orders o ON rbo.orderID = o.orderID
JOIN
    Markets m ON o.marketID = m.marketID
JOIN
    CryptoCurrencies c ON m.baseCurrency = c.currencyID
WHERE
    rbo.rank <= 10
UNION ALL
SELECT
    m.marketName,
    c.currencyName AS baseCurrency,
    'sell' AS orderType,
    rso.unitPrice,
    rso.volume
FROM
    RankedSellOrders rso
JOIN
    Orders o ON rso.orderID = o.orderID
JOIN
    Markets m ON o.marketID = m.marketID
JOIN
    CryptoCurrencies c ON m.baseCurrency = c.currencyID
WHERE
    rso.rank <= 10
ORDER BY
    baseCurrency,
    orderType,
    unitPrice DESC;
