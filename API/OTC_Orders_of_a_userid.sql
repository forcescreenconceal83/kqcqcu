SELECT 
    o.orderID,
    u.firstName || ' ' || u.lastName AS user_name,
    o.orderType,
    o.orderTimestamp,
    o.marketID,
    c1.symbol AS base_currency,
    c2.symbol AS quote_currency,
    oo.volume,
    oo.unitPrice,
    o.completionTimestamp
FROM 
    Users u
JOIN 
    Orders o ON u.userID = o.userID
JOIN 
    OTCOrders oo ON o.orderID = oo.orderID
JOIN 
    Markets m ON o.marketID = m.marketID
JOIN 
    CryptoCurrencies c1 ON m.baseCurrency = c1.currencyID
JOIN 
    CryptoCurrencies c2 ON m.quoteCurrency = c2.currencyID
WHERE 
    u.userID = %s
ORDER BY 
    o.orderTimestamp DESC;