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

-- -- Create a Currency table to combine the primary keys
-- CREATE TABLE Currency (
--     currencyID SERIAL PRIMARY KEY,
--     currencyType VARCHAR(10) CHECK (currencyType IN ('Crypto', 'Fiat')),
--     UNIQUE(currencyID, currencyType)
-- );

-- -- Insert data into the Currency table from CryptoCurrencies and FiatCurrencies
-- INSERT INTO Currency (currencyID, currencyType)
-- SELECT currencyID,
--     'Crypto'
-- FROM CryptoCurrencies
-- UNION ALL
-- SELECT currencyID,
--     'Fiat'
-- FROM FiatCurrencies;

-- Create Markets table to reference Currency
CREATE TABLE Markets (
    marketID SERIAL PRIMARY KEY,
    baseCurrency INT NOT NULL,
    quoteCurrency INT NOT NULL,
    marketName VARCHAR(100) NOT NULL,
    fee DECIMAL(5, 2) NOT NULL,
    currentPrice DECIMAL(20, 8) NOT NULL,
    FOREIGN KEY (baseCurrency) REFERENCES CryptoCurrencies(currencyID),
    FOREIGN KEY (quoteCurrency) REFERENCES CryptoCurrencies(currencyID)
);
    -- quoteCurrencyType VARCHAR(10) NOT NULL CHECK (quoteCurrencyType IN ('Crypto', 'Fiat')),
    -- FOREIGN KEY (baseCurrency, baseCurrencyType) REFERENCES Currency(currencyID, currencyType),
    -- baseCurrencyType VARCHAR(10) NOT NULL CHECK (baseCurrencyType IN ('Crypto', 'Fiat')),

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

-- Insert data into the Users table
INSERT INTO Users (firstName, lastName, email, password, nationalCode, phoneNumber, userAddress) VALUES
('George', 'Henderson', 'jenna50@example.com', 'password123', '743975494', '(603)210-8313x89995', 'Unit 1547 Box 0580 DPO AP 81129'),
('Joel', 'Foster', 'carlalawrence@example.net', 'password123', '6502998417', '001-389-652-7020x9639', '54708 Edwards Land North Kevin, MH 39348'),
('Dominique', 'Mora', 'ldavenport@example.com', 'password123', '531359258', '001-515-455-7748x098', '892 Arroyo Prairie Suite 077 Derrickport, WA 07475'),
('Wanda', 'Hunt', 'flemingnathan@example.net', 'password123', '1849245026', '393-933-0218x08620', '58066 Juan Loaf Apt. 230 Brianview, TN 36287'),
('Linda', 'Mitchell', 'xabbott@example.net', 'password123', '5298063518', '915-972-5615x678', '20132 Williams Row Thomasville, TX 96577'),
('Amanda', 'Lynch', 'dixonmichelle@example.org', 'password123', '9347287487', '546-684-2059x36823', '036 Gonzalez Dale South Katherinechester, VI 23218'),
('Ryan', 'Hamilton', 'larry31@example.com', 'password123', '8460528687', '+1-258-673-8768x96706', '998 Theresa Rapids Suite 814 East Madison, MA 92975'),
('Tracie', 'Welch', 'jenniferbowen@example.org', 'password123', '7273173512', '843.769.5999x636', '2052 Harris Springs Juliestad, PR 49556'),
('Nathan', 'Rodriguez', 'bergerdaisy@example.com', 'password123', '2857102185', '+1-243-825-3585', '59798 Stewart Lights Suite 305 East Christina, WY 64982'),
('Joseph', 'Cook', 'smithdonna@example.net', 'password123', '3545017224', '001-264-797-9464x9850', 'USNS Cole FPO AE 06772'),
('Travis', 'Foster', 'montgomeryjeffrey@example.org', 'password123', '1027526524', '832-663-9138x3936', '15157 Adam Rapid Apt. 324 Patrickview, VI 47794'),
('Nicholas', 'Brown', 'angela02@example.org', 'password123', '3719323485', '+1-312-467-2471', '58361 Garrett Inlet Apt. 760 North Annaville, NH 95619'),
('Heather', 'Cole', 'ryan07@example.net', 'password123', '1167109088', '978.685.5336x894', '5596 Crystal Course Suite 773 New Alyssamouth, NJ 24702'),
('Connor', 'Stewart', 'dcastro@example.net', 'password123', '4253267861', '405-504-2929x545', 'USNV Middleton FPO AE 63041'),
('Richard', 'Murphy', 'umckee@example.org', 'password123', '9463686704', '+1-599-371-0240x629', 'Unit 5700 Box 4848 DPO AP 43665');

-- Insert data into the BankAccounts table
INSERT INTO BankAccounts (bankAccountNumber, userID) VALUES
('8461138965650083', 1),
('1373724745685252', 2),
('3271605379896883', 3),
('6438313499959669', 4),
('965216435259953', 5),
('7729146151704948', 6),
('4334526065266840', 7),
('6283155972228993', 8),
('1129302222402104', 9),
('7222026668198733', 10),
('674983834898519', 11),
('1641573297163478', 12),
('1727065692559691', 13),
('3898084581115042', 14),
('2160508799514252', 15);

-- Insert data into the RialWallets table
INSERT INTO RialWallets (walletAddress, userID, RialBalance) VALUES
('83324cf5-d6b2-4d02-9671-3d4f4a4a6f18', 1, 8513.5009487),
('dfc26b1e-0d51-4b9c-bd94-5ceea773febc', 2, 8922.63419276),
('1db9d0b0-0b6d-4c02-87f0-b23dd955f628', 3, 9650.64048872),
('fc905371-29aa-4363-bc54-f90d0b7e106a', 4, 1639.23524775),
('18eab63d-f0b2-4393-855d-4ddb116046cf', 5, 7025.48967404),
('e347fd83-ca53-460f-a84b-498cae5b4910', 6, 2827.25757716),
('c41aa307-3084-4901-95cd-f0addd2f2a82', 7, 8980.02009835),
('a7b80c54-649e-40b8-a738-142ac0e801eb', 8, 5985.87093895),
('145a973a-83f0-4622-a9fc-b68cf37ff440', 9, 1116.09246973),
('1e15b5e1-5106-4ff4-b50e-03fcd14162c9', 10, 8360.60400254),
('5e99cb7b-a9e2-49dc-8260-c16d74ef6e87', 11, 119.71081409),
('763cdc5c-01e7-425b-ad56-0fa2928b1d45', 12, 9118.73055733),
('50eedd17-2261-4394-a392-52d9331c8499', 13, 3352.77627489),
('4987cb37-81ed-456d-ab01-9a6cfa4b6f22', 14, 2259.63381011),
('c249a468-d839-4508-8466-ef20416c92bb', 15, 443.05311802);

-- Insert data into the CryptoCurrencies table
INSERT INTO CryptoCurrencies (currencyName, symbol, description, launchDate, marketCap, website) VALUES
('Omni', 'POT', 'Might I image push the argue production maybe.', '2015-12-14', 205973603.29, 'http://oconnor-smith.org/'),
('XEM', 'XMR', 'Fish onto expert religious.', '2020-02-17', 216598354.11, 'https://www.alvarez.com/'),
('NEO', 'LTC', 'Upon feeling participant child research black actually.', '2004-02-14', 894793532.2, 'http://taylor.biz/'),
('Bitcoin', 'DASH', 'Through or agreement history may paper administration.', '2018-10-01', 422404384.92, 'https://www.campos.biz/'),
('Ethereum', 'VTC', 'Arm front television month computer spend.', '2023-04-14', 827831660.53, 'https://www.warner.biz/'),
('Emercoin', 'ADA', 'Month citizen develop.', '2011-11-16', 60939388.94, 'https://www.williams-davis.com/'),
('SwiftCoin', 'FTH', 'Security event produce current raise.', '2005-12-30', 491807650.97, 'https://wilkerson.com/'),
('Gridcoin', 'VTC', 'Ok owner offer party per vote.', '2005-03-24', 481438666.89, 'https://www.russell-cabrera.info/'),
('Zcash', 'MZC', 'Black interesting task fast ever gas always.', '2002-03-14', 187573596.78, 'http://www.jackson-mendoza.org/'),
('Primecoin', 'WAVES', 'Month same meet lay.', '2003-09-10', 158335824.1, 'https://barron.net/'),
('Ripple', 'ZEC', 'Entire anything cost election management light spring.', '2010-07-20', 407268923.13, 'https://www.singleton.com/'),
('Ethereum Classic', 'MZC', 'Always hard something get.', '2006-03-07', 540157019.13, 'http://www.dixon.org/'),
('DigitalNote', 'GRC', 'Edge pattern general whom we plan.', '2022-05-21', 7871377.46, 'https://petty.com/'),
('SwiftCoin', 'FTH', 'Entire seek act mission.', '2006-07-28', 812131471.44, 'https://edwards-kelly.com/'),
('Gridcoin', 'TIT', 'Wall paper approach maybe.', '2007-02-04', 580767660.84, 'http://www.robinson.com/');

-- Insert data into the EWallets table
INSERT INTO EWallets (walletAddress, userID, lockedBalance, freeBalance, cryptoID) VALUES
('83324cf5-d6b2-4d02-9671-3d4f4a4a6f18', 1, 1000.12345678, 2000.87654321, 1),
('dfc26b1e-0d51-4b9c-bd94-5ceea773febc', 2, 1500.12345678, 2500.87654321, 2),
('1db9d0b0-0b6d-4c02-87f0-b23dd955f628', 3, 2000.12345678, 3000.87654321, 3),
('fc905371-29aa-4363-bc54-f90d0b7e106a', 4, 2500.12345678, 3500.87654321, 4),
('18eab63d-f0b2-4393-855d-4ddb116046cf', 5, 3000.12345678, 4000.87654321, 5),
('e347fd83-ca53-460f-a84b-498cae5b4910', 6, 3500.12345678, 4500.87654321, 6),
('c41aa307-3084-4901-95cd-f0addd2f2a82', 7, 4000.12345678, 5000.87654321, 7),
('a7b80c54-649e-40b8-a738-142ac0e801eb', 8, 4500.12345678, 5500.87654321, 8),
('145a973a-83f0-4622-a9fc-b68cf37ff440', 9, 5000.12345678, 6000.87654321, 9),
('1e15b5e1-5106-4ff4-b50e-03fcd14162c9', 10, 5500.12345678, 6500.87654321, 10),
('5e99cb7b-a9e2-49dc-8260-c16d74ef6e87', 11, 6000.12345678, 7000.87654321, 11),
('763cdc5c-01e7-425b-ad56-0fa2928b1d45', 12, 6500.12345678, 7500.87654321, 12),
('50eedd17-2261-4394-a392-52d9331c8499', 13, 7000.12345678, 8000.87654321, 13),
('4987cb37-81ed-456d-ab01-9a6cfa4b6f22', 14, 7500.12345678, 8500.87654321, 14),
('c249a468-d839-4508-8466-ef20416c92bb', 15, 8000.12345678, 9000.87654321, 15);

-- Insert data into the BlockchainNetwork table
INSERT INTO BlockchainNetwork (name, protocol) VALUES
('experience Network', 'PoW'),
('day Network', 'PoW'),
('although Network', 'PoS'),
('pass Network', 'PoS'),
('attack Network', 'PoS'),
('only Network', 'PoS'),
('race Network', 'PoW'),
('four Network', 'PoS'),
('week Network', 'PoW'),
('blood Network', 'DPoS');

-- SELECT * FROM blockchainnetwork;

-- Insert data into the FiatCurrencies table
INSERT INTO FiatCurrencies (currencyCode, currencyName, symbol, country) VALUES
('KYD', 'Danish krone', '¥', 'Northern Mariana Islands'),
('XAF', 'Belarusian ruble', '¥', 'Togo'),
('NPR', 'Georgian lari', '£', 'Jordan'),
('MWK', 'Mexican peso', '€', 'Slovenia'),
('HUF', 'Bosnia and Herzegovina convertible mark', '¥', 'Trinidad and Tobago'),
('ERN', 'Maldivian rufiyaa', '€', 'Barbados'),
('KWD', 'Ugandan shilling', '£', 'Bangladesh'),
('GGP', 'Argentine peso', '$', 'Singapore'),
('MGA', 'Malaysian ringgit', '€', 'Turks and Caicos Islands'),
('NZD', 'Haitian gourde', '€', 'Romania'),
('ZMW', 'Manx pound', '£', 'Costa Rica'),
('DOP', 'Swiss franc', '$', 'Wallis and Futuna'),
('AED', 'Maldivian rufiyaa', '£', 'Western Sahara'),
('GHS', 'Philippine peso', '$', 'Guinea-Bissau'),
('GNF', 'Mexican peso', '¥', 'Myanmar');


-- Insert data into the CryptoBlockchain table
INSERT INTO CryptoBlockchain (blockchainNetworkID, currencyID) VALUES
(1, 1),
(4, 2),
(4, 3),
(1, 4),
(6, 5),
(6, 6),
(10, 7),
(8, 8),
(10, 9),
(4, 10),
(8, 11),
(9, 12),
(8, 13),
(6, 14),
(8, 15);

-- Insert data into the Currency table
-- INSERT INTO Currency (currencyID, currencyType) VALUES
-- (1, 'Crypto'),
-- (2, 'Crypto'),
-- (3, 'Crypto'),
-- (4, 'Crypto'),
-- (5, 'Crypto'),
-- (6, 'Crypto'),
-- (7, 'Crypto'),
-- (8, 'Crypto'),
-- (9, 'Crypto'),
-- (10, 'Crypto'),
-- (11, 'Crypto'),
-- (12, 'Crypto'),
-- (13, 'Crypto'),
-- (14, 'Crypto'),
-- (15, 'Crypto'),
-- (16, 'Fiat'),
-- (17, 'Fiat'),
-- (18, 'Fiat'),
-- (19, 'Fiat'),
-- (20, 'Fiat'),
-- (21, 'Fiat'),
-- (22, 'Fiat'),
-- (23, 'Fiat'),
-- (24, 'Fiat'),
-- (25, 'Fiat'),
-- (26, 'Fiat'),
-- (27, 'Fiat'),
-- (28, 'Fiat'),
-- (29, 'Fiat'),
-- (30, 'Fiat');

-- Insert data into the Markets table
-- INSERT INTO Markets (baseCurrency, baseCurrencyType, quoteCurrency, quoteCurrencyType, marketName, fee, currentPrice) VALUES
-- (1, 'Crypto', 16, 'Fiat', 'attorney Market', 0.71, 26283.0847503),
-- (2, 'Crypto', 17, 'Fiat', 'general Market', 0.12, 81907.89195228),
-- (3, 'Crypto', 18, 'Fiat', 'concern Market', 0.85, 2964.12109186),
-- (4, 'Crypto', 19, 'Fiat', 'clear Market', 0.79, 79090.23791287),
-- (5, 'Crypto', 20, 'Fiat', 'exactly Market', 0.25, 2722.40913865),
-- (6, 'Crypto', 21, 'Fiat', 'character Market', 0.3, 16330.75274044),
-- (7, 'Crypto', 22, 'Fiat', 'view Market', 0.08, 39552.14638836),
-- (8, 'Crypto', 23, 'Fiat', 'stage Market', 0.51, 17809.13624801),
-- (9, 'Crypto', 24, 'Fiat', 'old Market', 0.64, 8195.06524774),
-- (10, 'Crypto', 25, 'Fiat', 'effect Market', 0.95, 64018.33882205),
-- (11, 'Crypto', 26, 'Fiat', 'toward Market', 0.46, 91228.21801815),
-- (12, 'Crypto', 27, 'Fiat', 'western Market', 0.96, 5247.71324668),
-- (13, 'Crypto', 28, 'Fiat', 'by Market', 0.43, 44818.09930093),
-- (14, 'Crypto', 29, 'Fiat', 'music Market', 0.6, 98441.13464701),
-- (15, 'Crypto', 30, 'Fiat', 'really Market', 0.32, 69535.71735775);
-- Insert data into the Markets table
INSERT INTO Markets (baseCurrency, quoteCurrency, marketName, fee, currentPrice) VALUES
(1, 2, 'attorney Market', 0.71, 26283.0847503),
(2, 3, 'general Market', 0.12, 81907.89195228),
(3, 4, 'concern Market', 0.85, 2964.12109186),
(4, 5, 'clear Market', 0.79, 79090.23791287),
(5, 6, 'exactly Market', 0.25, 2722.40913865),
(6, 7, 'character Market', 0.3, 16330.75274044),
(7, 8, 'view Market', 0.08, 39552.14638836),
(8, 9, 'stage Market', 0.51, 17809.13624801),
(9, 10, 'old Market', 0.64, 8195.06524774),
(10, 11, 'effect Market', 0.95, 64018.33882205),
(11, 12, 'toward Market', 0.46, 91228.21801815),
(12, 13, 'western Market', 0.96, 5247.71324668),
(13, 14, 'by Market', 0.43, 44818.09930093),
(14, 15, 'music Market', 0.6, 98441.13464701),
(15, 1, 'really Market', 0.32, 69535.71735775);


-- Insert data into the Orders table
INSERT INTO Orders (userID, orderType, orderTimestamp, marketID, completionTimestamp) VALUES
(2, 'buy', '2024-01-28 07:47:07', 1, '2024-06-05 05:28:07'),
(3, 'buy', '2024-02-24 05:46:47', 2, '2024-03-28 12:05:42'),
(4, 'sell', '2024-04-07 04:26:22', 3, '2024-06-06 03:11:47'),
(5, 'buy', '2024-03-24 00:52:21', 4, '2024-05-29 21:44:08'),
(6, 'buy', '2024-05-29 18:07:37', 5, '2024-06-15 11:57:58'),
(7, 'sell', '2024-06-04 21:27:42', 6, '2024-05-02 23:18:34'),
(8, 'sell', '2024-05-13 04:01:30', 7, '2024-01-30 05:20:32'),
(9, 'buy', '2024-01-09 02:03:49', 8, '2024-06-05 14:29:55'),
(10, 'sell', '2024-05-25 16:33:41', 9, '2024-06-07 04:43:03'),
(11, 'buy', '2024-03-21 03:25:44', 10, '2024-04-29 04:09:11'),
(12, 'buy', '2024-03-01 14:38:22', 11, '2024-01-05 16:39:02'),
(13, 'sell', '2024-03-02 05:05:55', 12, '2024-03-26 03:17:21'),
(14, 'sell', '2024-04-17 11:25:06', 13, '2024-02-20 02:45:18'),
(15, 'sell', '2024-01-23 20:08:44', 14, '2024-04-30 19:20:20'),
(1, 'buy', '2024-01-13 01:30:37', 15, '2024-05-10 18:41:09');

-- Insert data into the OTCOrders table
INSERT INTO OTCOrders (orderID, adminID, volume, unitPrice) VALUES
(1, 113, 494.5281301, 9543.01070124),
(2, 106, 320.74947735, 9025.52368225),
(3, 187, 627.60237849, 4275.33263521),
(4, 162, 369.1566316, 2571.41719428),
(5, 160, 46.43614686, 9312.16472721),
(6, 12, 907.77261943, 8945.18035944),
(7, 1, 102.94257079, 2354.05452467),
(8, 151, 570.34454606, 5180.71271734),
(9, 53, 58.76981685, 7165.22766341),
(10, 176, 371.5016265, 2479.33049637),
(11, 123, 270.68231016, 1267.63969111),
(12, 140, 751.1020253, 3334.5615715),
(13, 180, 298.02595899, 9147.18049045),
(14, 175, 893.80162035, 6310.01911651),
(15, 72, 749.97063209, 8715.51221761);

-- Insert data into the P2POrders table
INSERT INTO P2POrders (orderID, userRole) VALUES
(1, 'Taker'),
(2, 'Maker'),
(3, 'Taker'),
(4, 'Maker'),
(5, 'Taker'),
(6, 'Maker'),
(7, 'Maker'),
(8, 'Maker'),
(9, 'Maker'),
(10, 'Maker'),
(11, 'Maker'),
(12, 'Maker'),
(13, 'Taker'),
(14, 'Taker'),
(15, 'Taker');

-- Insert data into the P2PUnitPriceMethod table
INSERT INTO P2PUnitPriceMethod (orderID, unitPrice, volume, filledVolume, orderStatus) VALUES
(1, 9686.86914041, 516.6353031, 914.51851355, 'closed'),
(2, 7494.42830832, 541.38470566, 64.07806676, 'open'),
(3, 291.85674139, 834.87441995, 743.3055771, 'cancelled'),
(4, 9187.33792192, 675.32665095, 308.10670787, 'open'),
(5, 7651.38079912, 699.88296596, 920.10975639, 'partially filled'),
(6, 7293.07414724, 418.57020777, 298.98789987, 'cancelled'),
(7, 782.31708655, 641.57430562, 937.17169631, 'open'),
(8, 5608.73549339, 397.07746625, 75.7818789, 'cancelled'),
(9, 8392.44275137, 761.39053506, 892.55993127, 'cancelled'),
(10, 6484.67403319, 240.90319254, 9.57359816, 'cancelled'),
(11, 6228.96880384, 738.05139701, 801.2350528, 'partially filled'),
(12, 1405.63574985, 109.05720941, 772.57589979, 'open'),
(13, 2107.45141664, 739.09350282, 350.64351786, 'closed'),
(14, 380.29207063, 593.50428982, 524.59593305, 'cancelled'),
(15, 7745.33674051, 52.27367095, 244.3533943, 'open');

-- Insert data into the P2PTotalPriceMethod table
INSERT INTO P2PTotalPriceMethod (orderID, totalPrice) VALUES
(1, 8542.99284768),
(2, 43973.95270736),
(3, 41724.35846224),
(4, 48793.82033001),
(5, 22635.53529096),
(6, 76367.97126217),
(7, 82458.56824304),
(8, 14370.31378934),
(9, 95094.36343415),
(10, 79280.56591237),
(11, 68672.02954545),
(12, 93400.75428708),
(13, 16663.68251907),
(14, 309.30207286),
(15, 80752.24065596);

-- Insert data into the P2PTotalVolumeMethod table
INSERT INTO P2PTotalVolumeMethod (orderID, totalVolume) VALUES
(1, 8752.15298593),
(2, 2352.74699335),
(3, 9061.41101444),
(4, 5683.05168596),
(5, 7255.24969741),
(6, 9546.13040806),
(7, 3901.69418198),
(8, 7494.55413646),
(9, 5068.81871279),
(10, 3263.74205791),
(11, 7880.85736334),
(12, 1681.5468198),
(13, 9184.79244289),
(14, 7985.28653299),
(15, 1810.62701084);

-- Insert data into the Transactions table
INSERT INTO Transactions (sourceWalletID, destinationWalletID, cryptoID, volume, timestamp, fee, blockchainNetworkID) VALUES
('83324cf5-d6b2-4d02-9671-3d4f4a4a6f18', 'dfc26b1e-0d51-4b9c-bd94-5ceea773febc', 1, 467.9740807, '2024-01-15 13:36:58', 2.71, 1),
('dfc26b1e-0d51-4b9c-bd94-5ceea773febc', '1db9d0b0-0b6d-4c02-87f0-b23dd955f628', 2, 368.57458881, '2024-04-09 00:37:27', 2.11, 2),
('1db9d0b0-0b6d-4c02-87f0-b23dd955f628', 'fc905371-29aa-4363-bc54-f90d0b7e106a', 3, 683.20519148, '2024-01-24 05:13:05', 2.92, 3),
('fc905371-29aa-4363-bc54-f90d0b7e106a', '18eab63d-f0b2-4393-855d-4ddb116046cf', 4, 500.17989821, '2024-05-17 14:27:01', 1.95, 4),
('18eab63d-f0b2-4393-855d-4ddb116046cf', 'e347fd83-ca53-460f-a84b-498cae5b4910', 5, 674.43611656, '2024-01-28 02:23:06', 2.14, 5),
('e347fd83-ca53-460f-a84b-498cae5b4910', 'c41aa307-3084-4901-95cd-f0addd2f2a82', 6, 653.69823324, '2024-05-13 10:02:29', 2.81, 6),
('c41aa307-3084-4901-95cd-f0addd2f2a82', 'a7b80c54-649e-40b8-a738-142ac0e801eb', 7, 259.86433996, '2024-05-22 13:40:39', 3.06, 7),
('a7b80c54-649e-40b8-a738-142ac0e801eb', '145a973a-83f0-4622-a9fc-b68cf37ff440', 8, 205.59718223, '2024-01-31 10:52:18', 3.83, 8),
('145a973a-83f0-4622-a9fc-b68cf37ff440', '1e15b5e1-5106-4ff4-b50e-03fcd14162c9', 9, 820.68806187, '2024-03-31 19:44:09', 3.91, 9),
('1e15b5e1-5106-4ff4-b50e-03fcd14162c9', '5e99cb7b-a9e2-49dc-8260-c16d74ef6e87', 10, 342.18025228, '2024-01-14 11:02:15', 1.84, 10);

-- SELECT * FROM Transactions;

-- Insert data into the Trades table
INSERT INTO Trades (orderID, tradeType, amount, price, tradeTimestamp, fee, makerUserID, takerUserID, makerTransactionID, takerTransactionID) VALUES
(1, 'buy', 228.31565539, 37374.42648483, '2024-02-14 15:33:25', 2.13, 1, 2, 1, 2),
(2, 'buy', 7898.56873754, 89157.466889, '2024-02-13 21:49:32', 0.03, 3, 4, 2, 3),
(3, 'sell', 4413.76402589, 58787.49630993, '2024-03-30 07:04:50', 2.88, 5, 6, 3, 4),
(4, 'buy', 9036.2979057, 17836.82901475, '2024-06-25 09:26:41', 0.38, 7, 8, 4, 5),
(5, 'buy', 2405.10821303, 77417.51407773, '2024-01-29 14:26:44', 2.36, 9, 10, 5, 6),
(6, 'buy', 4133.03383171, 46525.75938033, '2024-03-04 09:45:27', 2.68, 11, 12, 6, 7),
(7, 'sell', 6883.21755996, 40182.13497685, '2024-01-12 21:08:15', 0.76, 13, 14, 7, 8),
(8, 'buy', 6209.48713494, 22153.366941, '2024-01-31 01:25:14', 4.05, 1, 2, 8, 9),
(9, 'buy', 1716.53763124, 76639.5944366, '2024-04-11 06:51:49', 2.64, 3, 4, 9, 10),
(10, 'buy', 2836.14278906, 25343.79752045, '2024-06-10 20:37:43', 4.45, 5, 6, 10, 1),
(11, 'sell', 546.51687409, 74210.60398881, '2024-03-22 12:36:39', 2.52, 7, 8, 1, 2),
(12, 'buy', 9595.79194985, 71198.98024892, '2024-01-04 09:46:57', 2.01, 9, 10, 2, 3),
(13, 'sell', 9679.60944283, 28670.45428517, '2024-01-21 03:36:28', 2.5, 11, 12, 3, 4),
(14, 'sell', 2810.18558558, 32780.2888081, '2024-03-17 11:28:47', 0.97, 13, 14, 4, 5),
(15, 'sell', 7731.47510855, 55713.36806089, '2024-05-30 15:18:22', 1.71, 1, 2, 5, 6);

-- Insert data into the BankTransactions table
INSERT INTO BankTransactions (bankAccountID, transactionType, amount, currencyID, transactionDate) VALUES
('8461138965650083', 'Deposit', 2319.63, 1, '2024-06-26 08:30:17'),
('1373724745685252', 'Withdraw', 8828.57, 2, '2024-06-06 13:46:36'),
('3271605379896883', 'Withdraw', 5383.04, 3, '2024-04-01 06:50:54'),
('6438313499959669', 'Withdraw', 5290.11, 4, '2024-03-29 02:10:38'),
('965216435259953', 'Deposit', 7499.76, 5, '2024-03-22 01:21:16'),
('7729146151704948', 'Deposit', 5268.59, 6, '2024-06-02 02:40:10'),
('4334526065266840', 'Withdraw', 1712.84, 7, '2024-03-04 04:36:44'),
('6283155972228993', 'Deposit', 4078.74, 8, '2024-06-04 12:15:11'),
('1129302222402104', 'Withdraw', 5293.57, 9, '2024-05-24 07:32:03'),
('7222026668198733', 'Withdraw', 3653.63, 10, '2024-02-28 17:26:55'),
('674983834898519', 'Withdraw', 9555.76, 11, '2024-05-29 18:56:21'),
('1641573297163478', 'Deposit', 4761.65, 12, '2024-05-22 04:18:41'),
('1727065692559691', 'Withdraw', 7899.68, 13, '2024-03-08 11:46:20'),
('3898084581115042', 'Withdraw', 6056.54, 14, '2024-04-29 22:14:46'),
('2160508799514252', 'Withdraw', 3019.59, 15, '2024-04-17 13:03:28');

-- Adjust CryptoCurrencies and FiatCurrencies to reference Currency
-- ALTER TABLE CryptoCurrencies
-- ADD CONSTRAINT fk_currency FOREIGN KEY (currencyID) REFERENCES Currency(currencyID) ON DELETE CASCADE;
-- ALTER TABLE FiatCurrencies
-- ADD CONSTRAINT fk_currency FOREIGN KEY (currencyID) REFERENCES Currency(currencyID) ON DELETE CASCADE;
