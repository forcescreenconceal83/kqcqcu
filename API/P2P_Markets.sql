SELECT 
    m.marketID,
    m.marketName,
    c1.symbol AS base_currency,
    c2.symbol AS quote_currency,
    m.currentPrice AS current_price
FROM 
    Markets m
JOIN 
    CryptoCurrencies c1 ON m.baseCurrency = c1.currencyID
JOIN 
    CryptoCurrencies c2 ON m.quoteCurrency = c2.currencyID;
    