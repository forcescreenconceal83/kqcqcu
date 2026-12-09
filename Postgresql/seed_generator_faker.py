import random
from faker import Faker

fake = Faker()

def generate_users(n):
    users = []
    for _ in range(n):
        users.append(f"INSERT INTO Users (firstName, lastName, email, password, nationalCode, phoneNumber, userAddress) VALUES ('{fake.first_name()}', '{fake.last_name()}', '{fake.email()}', 'password123', '{fake.unique.random_number(digits=10)}', '{fake.phone_number()}', '{fake.address()}');")
    return users

def generate_bank_accounts(n):
    bank_accounts = []
    for i in range(1, n + 1):
        bank_accounts.append(f"INSERT INTO BankAccounts (bankAccountNumber, userID) VALUES ('{fake.unique.random_number(digits=16)}', {i});")
    return bank_accounts

def generate_rial_wallets(n):
    rial_wallets = []
    for i in range(1, n + 1):
        rial_wallets.append(f"INSERT INTO RialWallets (walletAddress, userID, RialBalance) VALUES ('{fake.unique.uuid4()}', {i}, {round(random.uniform(0, 10000), 8)});")
    return rial_wallets

def generate_crypto_currencies(n):
    crypto_currencies = []
    for _ in range(n):
        currency_name = fake.cryptocurrency_name()
        symbol = fake.cryptocurrency_code()
        crypto_currencies.append(f"INSERT INTO CryptoCurrencies (currencyName, symbol, description, launchDate, marketCap, website) VALUES ('{currency_name}', '{symbol}', '{fake.sentence()}', '{fake.date_this_century()}', {round(random.uniform(1000000, 1000000000), 2)}, '{fake.url()}');")
    return crypto_currencies

def generate_fiat_currencies(n):
    fiat_currencies = []
    for _ in range(n):
        currency_code = fake.currency_code()
        currency_name = fake.currency_name()
        fiat_currencies.append(f"INSERT INTO FiatCurrencies (currencyCode, currencyName, symbol, country) VALUES ('{currency_code}', '{currency_name}', '{fake.random_element(['$', '€', '£', '¥'])}', '{fake.country()}');")
    return fiat_currencies

def generate_transactions(n):
    transactions = []
    for _ in range(n):
        transactions.append(f"INSERT INTO Transactions (sourceWalletID, destinationWalletID, cryptoID, volume, timestamp, fee, blockchainNetworkID) VALUES ('{fake.unique.uuid4()}', '{fake.unique.uuid4()}', {random.randint(1, 200)}, {round(random.uniform(0.01, 1000), 8)}, '{fake.date_time_this_year()}', {round(random.uniform(0.01, 5), 2)}, {random.randint(1, 10)});")
    return transactions

def generate_bank_transactions(n):
    bank_transactions = []
    for _ in range(n):
        bank_transactions.append(f"INSERT INTO BankTransactions (bankAccountID, transactionType, amount, currencyID, transactionDate) VALUES ('{fake.unique.random_number(digits=16)}', '{fake.random_element(['Deposit', 'Withdraw'])}', {round(random.uniform(10, 10000), 2)}, {random.randint(1, 200)}, '{fake.date_time_this_year()}');")
    return bank_transactions

def generate_blockchain_network(n):
    blockchain_networks = []
    for _ in range(n):
        blockchain_networks.append(f"INSERT INTO BlockchainNetwork (name, protocol) VALUES ('{fake.word()} Network', '{fake.random_element(['PoW', 'PoS', 'DPoS'])}');")
    return blockchain_networks

def generate_crypto_blockchain(n):
    crypto_blockchain = []
    for _ in range(n):
        crypto_blockchain.append(f"INSERT INTO CryptoBlockchain (blockchainNetworkID, currencyID) VALUES ({random.randint(1, 10)}, {random.randint(1, 200)});")
    return crypto_blockchain

def generate_currency(n):
    currency = []
    for i in range(1, n + 1):
        if i <= 100:  # Assuming half are Crypto and half are Fiat
            currency.append(f"INSERT INTO Currency (currencyID, currencyType) VALUES ({i}, 'Crypto');")
        else:
            currency.append(f"INSERT INTO Currency (currencyID, currencyType) VALUES ({i}, 'Fiat');")
    return currency

def generate_markets(n):
    markets = []
    for _ in range(n):
        markets.append(f"INSERT INTO Markets (baseCurrency, baseCurrencyType, quoteCurrency, quoteCurrencyType, marketName, fee, currentPrice) VALUES ({random.randint(1, 200)}, '{fake.random_element(['Crypto', 'Fiat'])}', {random.randint(1, 200)}, '{fake.random_element(['Crypto', 'Fiat'])}', '{fake.word()} Market', {round(random.uniform(0.01, 1), 2)}, {round(random.uniform(0.01, 100000), 8)});")
    return markets

def generate_orders(n):
    orders = []
    for i in range(1, n + 1):
        orders.append(f"INSERT INTO Orders (userID, orderType, orderTimestamp, marketID, completionTimestamp) VALUES ({random.randint(1, 200)}, '{fake.random_element(['buy', 'sell'])}', '{fake.date_time_this_year()}', {random.randint(1, 200)}, '{fake.date_time_this_year()}');")
    return orders

def generate_otc_orders(n):
    otc_orders = []
    for i in range(1, n + 1):
        otc_orders.append(f"INSERT INTO OTCOrders (orderID, adminID, volume, unitPrice) VALUES ({i}, {random.randint(1, 200)}, {round(random.uniform(0.01, 1000), 8)}, {round(random.uniform(0.01, 10000), 8)});")
    return otc_orders

def generate_p2p_orders(n):
    p2p_orders = []
    for i in range(1, n + 1):
        p2p_orders.append(f"INSERT INTO P2POrders (orderID, userRole) VALUES ({i}, '{fake.random_element(['Maker', 'Taker'])}');")
    return p2p_orders

def generate_p2p_unit_price_method(n):
    p2p_unit_price_method = []
    for i in range(1, n + 1):
        p2p_unit_price_method.append(f"INSERT INTO P2PUnitPriceMethod (orderID, unitPrice, volume, filledVolume, orderStatus) VALUES ({i}, {round(random.uniform(0.01, 10000), 8)}, {round(random.uniform(0.01, 1000), 8)}, {round(random.uniform(0, 1000), 8)}, '{fake.random_element(['open', 'closed', 'partially filled', 'cancelled'])}');")
    return p2p_unit_price_method

def generate_p2p_total_price_method(n):
    p2p_total_price_method = []
    for i in range(1, n + 1):
        p2p_total_price_method.append(f"INSERT INTO P2PTotalPriceMethod (orderID, totalPrice) VALUES ({i}, {round(random.uniform(0.01, 100000), 8)});")
    return p2p_total_price_method

def generate_p2p_total_volume_method(n):
    p2p_total_volume_method = []
    for i in range(1, n + 1):
        p2p_total_volume_method.append(f"INSERT INTO P2PTotalVolumeMethod (orderID, totalVolume) VALUES ({i}, {round(random.uniform(0.01, 10000), 8)});")
    return p2p_total_volume_method

def generate_trades(n):
    trades = []
    for i in range(1, n + 1):
        trades.append(f"INSERT INTO Trades (orderID, tradeType, amount, price, tradeTimestamp, fee, makerUserID, takerUserID, makerTransactionID, takerTransactionID) VALUES ({i}, '{fake.random_element(['buy', 'sell'])}', {round(random.uniform(0.01, 10000), 8)}, {round(random.uniform(0.01, 100000), 8)}, '{fake.date_time_this_year()}', {round(random.uniform(0.01, 5), 2)}, {random.randint(1, 200)}, {random.randint(1, 200)}, {random.randint(1, 200)}, {random.randint(1, 200)});")
    return trades

if __name__ == "__main__":
    n = 15
    users = generate_users(n)
    bank_accounts = generate_bank_accounts(n)
    rial_wallets = generate_rial_wallets(n)
    crypto_currencies = generate_crypto_currencies(n)
    fiat_currencies = generate_fiat_currencies(n)
    transactions = generate_transactions(n)
    bank_transactions = generate_bank_transactions(n)
    blockchain_network = generate_blockchain_network(10)
    crypto_blockchain = generate_crypto_blockchain(n)
    currency = generate_currency(n)
    markets = generate_markets(n)
    orders = generate_orders(n)
    otc_orders = generate_otc_orders(n)
    p2p_orders = generate_p2p_orders(n)
    p2p_unit_price_method = generate_p2p_unit_price_method(n)
    p2p_total_price_method = generate_p2p_total_price_method(n)
    p2p_total_volume_method = generate_p2p_total_volume_method(n)
    trades = generate_trades(n)

    # Combine all SQL statements
    all_inserts = users + bank_accounts + rial_wallets + crypto_currencies + fiat_currencies + transactions + bank_transactions + blockchain_network + crypto_blockchain + currency + markets + orders + otc_orders + p2p_orders + p2p_unit_price_method + p2p_total_price_method + p2p_total_volume_method + trades

    # Write to seed.sql file
    with open("Postgresql\seed_shorter_version.sql", "w", encoding='utf-8') as f:
        for line in all_inserts:
            f.write(line + "\n")