SELECT 
    c.currencyName,
    p.unitPrice,
    o.orderType,
    SUM(p.volume - p.filledVolume) AS totalVolume
FROM 
    P2PUnitPriceMethod p
JOIN 
    Orders o ON p.orderID = o.orderID
JOIN 
    Markets m ON o.marketID = m.marketID
JOIN 
    CryptoCurrencies c ON m.baseCurrency = c.currencyID
WHERE 
    o.orderType IN ('buy', 'sell')
GROUP BY 
    c.currencyName, p.unitPrice, o.orderType
ORDER BY 
    c.currencyName, p.unitPrice, o.orderType;