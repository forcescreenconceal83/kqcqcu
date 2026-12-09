-- DELETE DATABASE crypto;
-- CREATE DATABASE crypto;

-- Drop existing tables
DROP TABLE IF EXISTS Users CASCADE;
DROP TABLE IF EXISTS BankAccounts CASCADE;
DROP TABLE IF EXISTS RialWallets CASCADE;
DROP TABLE IF EXISTS CryptoCurrencies CASCADE;
DROP TABLE IF EXISTS EWallets CASCADE;
DROP TABLE IF EXISTS FiatCurrencies CASCADE;
DROP TABLE IF EXISTS BlockchainNetwork CASCADE;
DROP TABLE IF EXISTS Transactions CASCADE;
DROP TABLE IF EXISTS BankTransactions CASCADE;
DROP TABLE IF EXISTS CryptoBlockchain CASCADE;
DROP TABLE IF EXISTS Currency CASCADE;
DROP TABLE IF EXISTS Markets CASCADE;
DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS OTCOrders CASCADE;
DROP TABLE IF EXISTS P2POrders CASCADE;
DROP TABLE IF EXISTS P2PUnitPriceMethod CASCADE;
DROP TABLE IF EXISTS P2PTotalPriceMethod CASCADE;
DROP TABLE IF EXISTS P2PTotalVolumeMethod CASCADE;
DROP TABLE IF EXISTS Trades CASCADE;

CREATE TABLE Users (
    userID SERIAL PRIMARY KEY,
    firstName VARCHAR(100) NOT NULL,
    lastName VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    PASSWORD VARCHAR(100) NOT NULL,
    nationalCode VARCHAR(50) UNIQUE,
    phoneNumber VARCHAR(50) UNIQUE,
    userAddress TEXT
);

CREATE TABLE BankAccounts (
    bankAccountNumber VARCHAR(50) PRIMARY KEY,
    userID INT REFERENCES Users(userID)
);

CREATE TABLE RialWallets (
    walletAddress VARCHAR(50) PRIMARY KEY,
    userID INT REFERENCES Users(userID),
    RialBalance DECIMAL(20, 8) DEFAULT 0
);

CREATE TABLE CryptoCurrencies (
    currencyID SERIAL PRIMARY KEY,
    currencyName VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    description TEXT,
    launchDate DATE,
    marketCap DECIMAL(20, 2),
    website VARCHAR(100)
);

CREATE TABLE EWallets (
    walletAddress VARCHAR(50) PRIMARY KEY,
    userID INT REFERENCES Users(userID),
    lockedBalance DECIMAL(20, 8) DEFAULT 0,
    freeBalance DECIMAL(20, 8) DEFAULT 0,
    totalBalance DECIMAL(20, 8) GENERATED ALWAYS AS (lockedBalance + freeBalance) STORED,
    cryptoID INT REFERENCES CryptoCurrencies(currencyID)
);

CREATE TABLE FiatCurrencies (
    currencyID SERIAL PRIMARY KEY,
    currencyCode VARCHAR(3) UNIQUE NOT NULL,
    currencyName VARCHAR(50) NOT NULL,
    symbol VARCHAR(10),
    country VARCHAR(50)
);

CREATE TABLE BlockchainNetwork (
    blockchainNetworkID SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    protocol VARCHAR(50) NOT NULL
);

CREATE TABLE Transactions (
    transactionID SERIAL PRIMARY KEY,
    sourceWalletID VARCHAR(50) REFERENCES EWallets(walletAddress),
    destinationWalletID VARCHAR(50) REFERENCES EWallets(walletAddress),
    cryptoID INT REFERENCES CryptoCurrencies(currencyID),
    volume DECIMAL(20, 8) NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    fee DECIMAL(5, 2),
    blockchainNetworkID INT REFERENCES BlockchainNetwork(blockchainNetworkID)
);

CREATE TABLE BankTransactions (
    bankTransactionID SERIAL PRIMARY KEY,
    bankAccountID VARCHAR(50) REFERENCES BankAccounts(bankAccountNumber),
    transactionType VARCHAR(10) CHECK (transactionType IN ('Deposit', 'Withdraw')),
    amount DECIMAL(20, 2) NOT NULL,
    currencyID INT REFERENCES FiatCurrencies(currencyID),
    transactionDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);



-- Map BlockchainNetwork to CryptoCurrencies
CREATE TABLE CryptoBlockchain (
    blockchainNetworkID INT REFERENCES BlockchainNetwork(blockchainNetworkID),
    currencyID INT REFERENCES CryptoCurrencies(currencyID),
    PRIMARY KEY (blockchainNetworkID, currencyID)
);

-- Create a Currency table to combine the primary keys
CREATE TABLE Currency (
    currencyID SERIAL PRIMARY KEY,
    currencyType VARCHAR(10) CHECK (currencyType IN ('Crypto', 'Fiat')),
    UNIQUE(currencyID, currencyType)
);

-- Insert data into the Currency table from CryptoCurrencies and FiatCurrencies
INSERT INTO Currency (currencyID, currencyType)
SELECT currencyID,
    'Crypto'
FROM CryptoCurrencies
UNION ALL
SELECT currencyID,
    'Fiat'
FROM FiatCurrencies;

-- Adjust CryptoCurrencies and FiatCurrencies to reference Currency
ALTER TABLE CryptoCurrencies
ADD CONSTRAINT fk_currency FOREIGN KEY (currencyID) REFERENCES Currency(currencyID) ON DELETE CASCADE;
ALTER TABLE FiatCurrencies
ADD CONSTRAINT fk_currency FOREIGN KEY (currencyID) REFERENCES Currency(currencyID) ON DELETE CASCADE;

-- Create Markets table to reference Currency
CREATE TABLE Markets (
    marketID SERIAL PRIMARY KEY,
    baseCurrency INT NOT NULL,
    baseCurrencyType VARCHAR(10) NOT NULL CHECK (baseCurrencyType IN ('Crypto', 'Fiat')),
    quoteCurrency INT NOT NULL,
    quoteCurrencyType VARCHAR(10) NOT NULL CHECK (quoteCurrencyType IN ('Crypto', 'Fiat')),
    marketName VARCHAR(100) NOT NULL,
    fee DECIMAL(5, 2) NOT NULL,
    currentPrice DECIMAL(20, 8) NOT NULL,
    FOREIGN KEY (baseCurrency, baseCurrencyType) REFERENCES Currency(currencyID, currencyType),
    FOREIGN KEY (quoteCurrency, quoteCurrencyType) REFERENCES Currency(currencyID, currencyType)
);

CREATE TABLE Orders (
    orderID SERIAL PRIMARY KEY,
    userID INT REFERENCES Users(userID),
    orderType VARCHAR(10) CHECK (orderType IN ('buy', 'sell')),
    orderTimestamp TIMESTAMP NOT NULL,
    marketID INT REFERENCES Markets(marketID),
    completionTimestamp TIMESTAMP
);

CREATE TABLE OTCOrders (
    orderID INT PRIMARY KEY REFERENCES Orders(orderID),
    adminID INT,
    volume DECIMAL(20, 8) NOT NULL,
    unitPrice DECIMAL(20, 8) NOT NULL
);

CREATE TABLE P2POrders (
    orderID INT PRIMARY KEY REFERENCES Orders(orderID),
    userRole VARCHAR(10) CHECK (userRole IN ('Maker', 'Taker'))
);

CREATE TABLE P2PUnitPriceMethod (
    orderID INT PRIMARY KEY REFERENCES P2POrders(orderID),
    unitPrice DECIMAL(20, 8) NOT NULL,
    volume DECIMAL(20, 8) NOT NULL,
    filledVolume DECIMAL(20, 8) DEFAULT 0,
    orderStatus VARCHAR(50) CHECK (
        orderStatus IN (
            'open',
            'closed',
            'partially filled',
            'cancelled'
        )
    )
);

CREATE TABLE P2PTotalPriceMethod (
    orderID INT PRIMARY KEY REFERENCES P2POrders(orderID),
    totalPrice DECIMAL(20, 8) NOT NULL
);

CREATE TABLE P2PTotalVolumeMethod (
    orderID INT PRIMARY KEY REFERENCES P2POrders(orderID),
    totalVolume DECIMAL(20, 8) NOT NULL
);

CREATE TABLE Trades (
    tradeID SERIAL PRIMARY KEY,
    orderID INT REFERENCES Orders(orderID),
    tradeType VARCHAR(10) CHECK (tradeType IN ('buy', 'sell')),
    amount DECIMAL(20, 8) NOT NULL,
    price DECIMAL(20, 8) NOT NULL,
    tradeTimestamp TIMESTAMP NOT NULL,
    fee DECIMAL(5, 2),
    makerUserID INT REFERENCES Users(userID),
    takerUserID INT REFERENCES Users(userID),
    makerTransactionID INT REFERENCES Transactions(transactionID),
    takerTransactionID INT REFERENCES Transactions(transactionID)
);



CREATE TABLE OrderBook(
    orderBookID SERIAL PRIMARY KEY,
    orderID INT REFERENCES Orders( orderID),
    buyOrderBookID INT REFERENCES BuyOrderBook(buyOrderBookID),
    sellOrderBookID INT REFERENCES SellOrderBook( sellOrderBookID),
    );

CREATE TABLE BuyOrderBook (
	buyOrderBookID SERIAL PRIMARY KEY,
);

CREATE TABLE SellOrderBook (
	sellOrderBookID SERIAL PRIMARY KEY,
);
    
