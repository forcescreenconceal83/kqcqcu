CREATE INDEX IF NOT EXISTS datePlacedIdx ON Trades(tradeTimestamp);

CREATE INDEX IF NOT EXISTS walletIdIdx ON Transactions(sourceWalletID);

CREATE INDEX IF NOT EXISTS amountIdx ON Orders(orderID);