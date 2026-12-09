SELECT
    m.marketID,
    m.marketName,
    m.baseCurrency,
    m.quoteCurrency,
    t.price AS latestPrice,
    t.tradeTimestamp AS latestTradeTimestamp
FROM
    Markets m
JOIN
    (SELECT
         o.marketID,
         MAX(t.tradeTimestamp) AS latestTradeTimestamp
     FROM
         Trades t
     JOIN
         Orders o ON t.orderID = o.orderID
     GROUP BY
         o.marketID) latestTrades
    ON m.marketID = latestTrades.marketID
JOIN
    Trades t
    ON t.tradeTimestamp = latestTrades.latestTradeTimestamp
JOIN
    Orders o
    ON t.orderID = o.orderID AND o.marketID = m.marketID
ORDER BY
    m.marketID;

-- [
--   {
--     "marketid": 1,
--     "marketname": "attorney Market",
--     "basecurrency": 1,
--     "quotecurrency": 2,
--     "latestprice": "37374.42648483",
--     "latesttradetimestamp": "2024-02-14 15:33:25"
--   },
--   {
--     "marketid": 2,
--     "marketname": "general Market",
--     "basecurrency": 2,
--     "quotecurrency": 3,
--     "latestprice": "89157.46688900",
--     "latesttradetimestamp": "2024-02-13 21:49:32"
--   },
--   {
--     "marketid": 3,
--     "marketname": "concern Market",
--     "basecurrency": 3,
--     "quotecurrency": 4,
--     "latestprice": "58787.49630993",
--     "latesttradetimestamp": "2024-03-30 07:04:50"
--   },
--   {
--     "marketid": 4,
--     "marketname": "clear Market",
--     "basecurrency": 4,
--     "quotecurrency": 5,
--     "latestprice": "17836.82901475",
--     "latesttradetimestamp": "2024-06-25 09:26:41"
--   },
--   {
--     "marketid": 5,
--     "marketname": "exactly Market",
--     "basecurrency": 5,
--     "quotecurrency": 6,
--     "latestprice": "77417.51407773",
--     "latesttradetimestamp": "2024-01-29 14:26:44"
--   },
--   {
--     "marketid": 6,
--     "marketname": "character Market",
--     "basecurrency": 6,
--     "quotecurrency": 7,
--     "latestprice": "46525.75938033",
--     "latesttradetimestamp": "2024-03-04 09:45:27"
--   },
--   {
--     "marketid": 7,
--     "marketname": "view Market",
--     "basecurrency": 7,
--     "quotecurrency": 8,
--     "latestprice": "40182.13497685",
--     "latesttradetimestamp": "2024-01-12 21:08:15"
--   },
--   {
--     "marketid": 8,
--     "marketname": "stage Market",
--     "basecurrency": 8,
--     "quotecurrency": 9,
--     "latestprice": "22153.36694100",
--     "latesttradetimestamp": "2024-01-31 01:25:14"
--   },
--   {
--     "marketid": 9,
--     "marketname": "old Market",
--     "basecurrency": 9,
--     "quotecurrency": 10,
--     "latestprice": "76639.59443660",
--     "latesttradetimestamp": "2024-04-11 06:51:49"
--   },
--   {
--     "marketid": 10,
--     "marketname": "effect Market",
--     "basecurrency": 10,
--     "quotecurrency": 11,
--     "latestprice": "25343.79752045",
--     "latesttradetimestamp": "2024-06-10 20:37:43"
--   },
--   {
--     "marketid": 11,
--     "marketname": "toward Market",
--     "basecurrency": 11,
--     "quotecurrency": 12,
--     "latestprice": "74210.60398881",
--     "latesttradetimestamp": "2024-03-22 12:36:39"
--   },
--   {
--     "marketid": 12,
--     "marketname": "western Market",
--     "basecurrency": 12,
--     "quotecurrency": 13,
--     "latestprice": "71198.98024892",
--     "latesttradetimestamp": "2024-01-04 09:46:57"
--   },
--   {
--     "marketid": 13,
--     "marketname": "by Market",
--     "basecurrency": 13,
--     "quotecurrency": 14,
--     "latestprice": "28670.45428517",
--     "latesttradetimestamp": "2024-01-21 03:36:28"
--   },
--   {
--     "marketid": 14,
--     "marketname": "music Market",
--     "basecurrency": 14,
--     "quotecurrency": 15,
--     "latestprice": "32780.28880810",
--     "latesttradetimestamp": "2024-03-17 11:28:47"
--   },
--   {
--     "marketid": 15,
--     "marketname": "really Market",
--     "basecurrency": 15,
--     "quotecurrency": 1,
--     "latestprice": "55713.36806089",
--     "latesttradetimestamp": "2024-05-30 15:18:22"
--   }
-- ]