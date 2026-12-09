-- Insert Users
INSERT INTO Users (
        firstName,
        lastName,
        email,
        PASSWORD,
        nationalCode,
        phoneNumber,
        userAddress
    )
VALUES (
        'John',
        'Doe',
        'john.doe@example.com',
        'password123',
        '1234567890',
        '555-555-5555',
        '123 Main St, Anytown, USA'
    ),
    (
        'Jane',
        'Smith',
        'jane.smith@example.com',
        'password123',
        '1234567891',
        '555-555-5556',
        '456 Elm St, Anytown, USA'
    ),
    -- Add more records here
;

-- Insert BankAccounts
INSERT INTO BankAccounts (bankAccountNumber, userID)
VALUES ('1234567890123456', 1),
    ('1234567890123457', 2),
    -- Add more records here
;

-- Insert RialWallets
INSERT INTO RialWallets (walletAddress, userID, RialBalance)
VALUES ('wallet1', 1, 1000.00),
    ('wallet2', 2, 1500.50),
    -- Add more records here
;

-- Insert CryptoCurrencies
INSERT INTO CryptoCurrencies (
        currencyName,
        symbol,
        description,
        launchDate,
        marketCap,
        website
    )
VALUES (
        'Bitcoin',
        'BTC',
        'First cryptocurrency',
        '2009-01-03',
        600000000000.00,
        'https://bitcoin.org'
    ),
    (
        'Ethereum',
        'ETH',
        'Decentralized platform',
        '2015-07-30',
        200000000000.00,
        'https://ethereum.org'
    ),
    -- Add more records here
;

-- Insert FiatCurrencies
INSERT INTO FiatCurrencies (currencyCode, currencyName, symbol, country)
VALUES ('USD', 'US Dollar', '$', 'USA'),
    ('EUR', 'Euro', '€', 'Eurozone'),
    -- Add more records here
;

-- Insert Transactions
INSERT INTO Transactions (
        sourceWalletID,
        destinationWalletID,
        cryptoID,
        volume,
        timestamp,
        fee,
        blockchainNetworkID
    )
VALUES (
        'wallet1',
        'wallet2',
        1,
        0.5,
        '2023-06-28 12:00:00',
        0.01,
        1
    ),
    (
        'wallet2',
        'wallet1',
        2,
        1.0,
        '2023-06-28 13:00:00',
        0.02,
        2
    ),
    -- Add more records here
;

-- Insert BankTransactions
INSERT INTO BankTransactions (
        bankAccountID,
        transactionType,
        amount,
        currencyID,
        transactionDate
    )
VALUES (
        '1234567890123456',
        'Deposit',
        1000.00,
        1,
        '2023-06-28 12:00:00'
    ),
    (
        '1234567890123457',
        'Withdraw',
        500.00,
        1,
        '2023-06-28 13:00:00'
    ),
    -- Add more records here
;

-- Insert BlockchainNetwork
INSERT INTO BlockchainNetwork (name, protocol)
VALUES ('Bitcoin', 'PoW'),
    ('Ethereum', 'PoS'),
    -- Add more records here
;

-- Insert CryptoBlockchain
INSERT INTO CryptoBlockchain (blockchainNetworkID, currencyID)
VALUES (1, 1),
    (2, 2),
    -- Add more records here
;

-- Insert Currency
INSERT INTO Currency (currencyID, currencyType)
VALUES (1, 'Crypto'),
    (2, 'Crypto'),
    (3, 'Fiat'),
    (4, 'Fiat'),
    -- Add more records here
;

-- Insert Markets
INSERT INTO Markets (
        baseCurrency,
        baseCurrencyType,
        quoteCurrency,
        quoteCurrencyType,
        marketName,
        fee,
        currentPrice
    )
VALUES (1, 'Crypto', 3, 'Fiat', 'BTC/USD', 0.1, 30000.00),
    (2, 'Crypto', 3, 'Fiat', 'ETH/USD', 0.1, 2000.00),
    -- Add more records here
;

-- Insert Orders
INSERT INTO Orders (
        userID,
        orderType,
        orderTimestamp,
        marketID,
        completionTimestamp
    )
VALUES (
        1,
        'buy',
        '2023-06-28 12:00:00',
        1,
        '2023-06-28 12:30:00'
    ),
    (
        2,
        'sell',
        '2023-06-28 13:00:00',
        2,
        '2023-06-28 13:30:00'
    ),
    -- Add more records here
;

-- Insert OTCOrders
INSERT INTO OTCOrders (orderID, adminID, volume, unitPrice)
VALUES (1, 1, 0.5, 30000.00),
    (2, 2, 1.0, 2000.00),
    -- Add more records here
;

-- Insert P2POrders
INSERT INTO P2POrders (orderID, userRole)
VALUES (1, 'Maker'),
    (2, 'Taker'),
    -- Add more records here
;

-- Insert P2PUnitPriceMethod
INSERT INTO P2PUnitPriceMethod (
        orderID,
        unitPrice,
        volume,
        filledVolume,
        orderStatus
    )
VALUES (1, 30000.00, 0.5, 0.25, 'partially filled'),
    (2, 2000.00, 1.0, 1.0, 'closed'),
    -- Add more records here
;

-- Insert P2PTotalPriceMethod
INSERT INTO P2PTotalPriceMethod (orderID, totalPrice)
VALUES (1, 15000.00),
    (2, 2000.00),
    -- Add more records here
;

-- Insert P2PTotalVolumeMethod
INSERT INTO P2PTotalVolumeMethod (orderID, totalVolume)
VALUES (1, 0.5),
    (2, 1.0),
    -- Add more records here
;

-- Insert Trades
INSERT INTO Trades (
        orderID,
        tradeType,
        amount,
        price,
        tradeTimestamp,
        fee,
        makerUserID,
        takerUserID,
        makerTransactionID,
        takerTransactionID
    )
VALUES (
        1,
        'buy',
        0.5,
        30000.00,
        '2023-06-28 12:30:00',
        0.01,
        1,
        2,
        1,
        2
    ),
    (
        2,
        'sell',
        1.0,
        2000.00,
        '2023-06-28 13:30:00',
        0.02,
        2,
        1,
        2,
        1
    ),
    -- Add more records here
;