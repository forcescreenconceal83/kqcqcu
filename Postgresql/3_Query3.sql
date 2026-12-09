WITH LatestMarketPrices AS (
    SELECT
        m.baseCurrency,
        m.currentPrice AS latestPrice
    FROM
        Markets m
    WHERE
        m.quoteCurrency = (SELECT currencyID FROM FiatCurrencies WHERE currencyCode = 'IRR') -- Assuming 'IRR' is the Rial currency code
),
UserCryptoBalances AS (
    SELECT
        e.userID,
        e.cryptoID,
        SUM(e.totalBalance) AS totalCryptoBalance
    FROM
        EWallets e
    GROUP BY
        e.userID, e.cryptoID
),
UserRialBalances AS (
    SELECT
        r.userID,
        SUM(r.RialBalance) AS totalRialBalance
    FROM
        RialWallets r
    GROUP BY
        r.userID
),
TotalUserBalances AS (
    SELECT
        u.userID,
        COALESCE(urb.totalRialBalance, 0) + COALESCE(SUM(ucb.totalCryptoBalance * lmp.latestPrice), 0) AS totalBalanceInRial
    FROM
        Users u
    LEFT JOIN
        UserRialBalances urb ON u.userID = urb.userID
    LEFT JOIN
        UserCryptoBalances ucb ON u.userID = ucb.userID
    LEFT JOIN
        LatestMarketPrices lmp ON ucb.cryptoID = lmp.baseCurrency
    GROUP BY
        u.userID, urb.totalRialBalance
)
SELECT
    u.userID,
    u.firstName,
    u.lastName,
    tub.totalBalanceInRial
FROM
    Users u
JOIN
    TotalUserBalances tub ON u.userID = tub.userID;
