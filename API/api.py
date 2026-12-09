import os

from flask import Flask, request, jsonify
import psycopg2
from psycopg2.extras import RealDictCursor

app = Flask(__name__)

# Database connection details, overridable from the environment
DB_HOST = os.environ.get("DB_HOST", "localhost")
DB_PORT = int(os.environ.get("DB_PORT", 5433))
DB_NAME = os.environ.get("DB_NAME", "crypto")
DB_USER = os.environ.get("DB_USER", "postgres")
DB_PASS = os.environ.get("DB_PASS", "postgres")

# Function to establish database connection
def get_db_connection():
    connection = psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASS
    )
    return connection

@app.route('/health', methods=['GET'])
def health():
    return 'ok'

# OTC Prices Endpoint
# http://127.0.0.1:5000/api/otc/prices
@app.route('/api/otc/prices', methods=['GET'])
def get_otc_prices():
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        cursor.execute("""
            SELECT c.symbol as currency, o.unitPrice as buy_price, o.unitPrice as sell_price
            FROM OTCOrders o
            JOIN Orders ord ON o.orderID = ord.orderID
            JOIN Markets m ON ord.marketID = m.marketID
            JOIN CryptoCurrencies c ON m.baseCurrency = c.currencyID
        """)
        prices = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(prices)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# P2P Markets Endpoint
# http://127.0.0.1:5000/api/markets
@app.route('/api/markets', methods=['GET'])
def get_markets():
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        cursor.execute("""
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
        """)
        markets = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(markets)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# OTC Orders Endpoint
# http://127.0.0.1:5000/api/otc/orders?userId=1
@app.route('/api/otc/orders', methods=['GET'])
def get_otc_orders():
    user_id = request.args.get('userId')
    if not user_id:
        return jsonify({"error": "userId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        cursor.execute("""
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
        """, (user_id,))
        orders = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(orders)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# P2P Orders Endpoint
# https://127.0.0.1:5000/api/p2p/orders?userId=1
# https://127.0.0.1:5000/api/p2p/orders?userId=1&status=completed
@app.route('/api/p2p/orders', methods=['GET'])
def get_p2p_orders():
    user_id = request.args.get('userId')
    status = request.args.get('status')
    if not user_id:
        return jsonify({"error": "userId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        query = """
            SELECT
                o.orderID,
                o.userID,
                c.symbol AS currency,
                CASE
                    WHEN p2pMethod.unitPrice IS NOT NULL THEN p2pMethod.volume - p2pMethod.filledVolume
                    WHEN p2pTotalVolume.totalVolume IS NOT NULL THEN p2pTotalVolume.totalVolume - COALESCE((SELECT SUM(filledVolume) FROM P2PUnitPriceMethod WHERE orderID = p2pTotalVolume.orderID), 0)
                END AS amount,
                COALESCE(p2pMethod.unitPrice, p2pTotalPrice.totalPrice) AS price,
                COALESCE(p2pMethod.orderStatus, 'open') AS status
            FROM
                Orders o
            JOIN
                Markets m ON o.marketID = m.marketID
            JOIN
                CryptoCurrencies c ON m.baseCurrency = c.currencyID
            LEFT JOIN
                P2POrders po ON o.orderID = po.orderID
            LEFT JOIN
                P2PUnitPriceMethod p2pMethod ON po.orderID = p2pMethod.orderID
            LEFT JOIN
                P2PTotalPriceMethod p2pTotalPrice ON po.orderID = p2pTotalPrice.orderID
            LEFT JOIN
                P2PTotalVolumeMethod p2pTotalVolume ON po.orderID = p2pTotalVolume.orderID
            WHERE
                o.userID = %s
        """
        params = [user_id]
        if status:
            query += """
                    AND (
                    '%s' IS NULL OR
                    p2pMethod.orderStatus = '%s'
                    );
                    """
            params.append(status)
        
        cursor.execute(query, params)
        orders = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(orders)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Set OTC Order Endpoint
@app.route('/api/otc/orders', methods=['POST'])
def set_otc_order():
    data = request.get_json()
    required_fields = ['userId', 'currency', 'amount', 'price', 'type']
    if not all(field in data for field in required_fields):
        return jsonify({"error": "Missing required fields"}), 400
    
    user_id = data['userId']
    currency = data['currency']
    amount = data['amount']
    price = data['price']
    order_type = data['type']

    try:
        connection = get_db_connection()
        cursor = connection.cursor()
        cursor.execute("""
            INSERT INTO Orders (userID, orderType, orderTimestamp, marketID)
            VALUES (%s, %s, now(), (SELECT marketID FROM Markets WHERE baseCurrency = (SELECT currencyID FROM CryptoCurrencies WHERE symbol = %s)))
            RETURNING orderID
        """, (user_id, order_type, currency))
        order_id = cursor.fetchone()[0]
        cursor.execute("""
            INSERT INTO OTCOrders (orderID, volume, unitPrice)
            VALUES (%s, %s, %s)
        """, (order_id, amount, price))
        connection.commit()
        cursor.close()
        connection.close()
        return jsonify({"orderID": order_id, "status": "success", "message": "Order set successfully"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Set P2P Order Endpoint
@app.route('/api/p2p/orders', methods=['POST'])
def set_p2p_order():
    data = request.get_json()
    required_fields = ['userId', 'marketId', 'amount', 'price', 'type']
    if not all(field in data for field in required_fields):
        return jsonify({"error": "Missing required fields"}), 400
    
    user_id = data['userId']
    market_id = data['marketId']
    amount = data['amount']
    price = data['price']
    order_type = data['type']

    try:
        connection = get_db_connection()
        cursor = connection.cursor()
        cursor.execute("""
            INSERT INTO Orders (userID, orderType, orderTimestamp, marketID)
            VALUES (%s, %s, now(), %s)
            RETURNING orderID
        """, (user_id, order_type, market_id))
        order_id = cursor.fetchone()[0]
        cursor.execute("""
            INSERT INTO P2POrders (orderID, userRole)
            VALUES (%s, %s)
        """, (order_id, 'Maker'))
        cursor.execute("""
            INSERT INTO P2PUnitPriceMethod (orderID, unitPrice, volume, orderStatus)
            VALUES (%s, %s, %s, %s)
        """, (order_id, price, amount, 'open'))
        connection.commit()
        cursor.close()
        connection.close()
        return jsonify({"orderID": order_id, "status": "success", "message": "Order set successfully"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Cancel OTC Order Endpoint
@app.route('/api/otc/orders', methods=['DELETE'])
def cancel_otc_order():
    order_id = request.args.get('orderId')
    if not order_id:
        return jsonify({"error": "orderId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor()
        cursor.execute("""
            UPDATE Orders
            SET orderStatus = 'cancelled'
            WHERE orderID = %s AND orderStatus != 'closed'
        """, (order_id,))
        connection.commit()
        cursor.close()
        connection.close()
        return jsonify({"orderID": order_id, "status": "success", "message": "Order cancelled successfully"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Cancel P2P Order Endpoint
@app.route('/api/p2p/orders', methods=['DELETE'])
def cancel_p2p_order():
    order_id = request.args.get('orderId')
    if not order_id:
        return jsonify({"error": "orderId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor()
        cursor.execute("""
            UPDATE P2PUnitPriceMethod
            SET orderStatus = 'cancelled'
            WHERE orderID = %s AND orderStatus != 'closed'
        """, (order_id,))
        connection.commit()
        cursor.close()
        connection.close()
        return jsonify({"orderID": order_id, "status": "success", "message": "Order cancelled successfully"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Wallet Management Endpoint
@app.route('/api/wallets', methods=['GET'])
def get_wallets():
    user_id = request.args.get('userId')
    if not user_id:
        return jsonify({"error": "userId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        cursor.execute("""
            SELECT walletAddress as wallet_id, userID as user_id, RialBalance as balance, 'Rial' as currency
            FROM RialWallets
            WHERE userID = %s
            UNION ALL
            SELECT walletAddress as wallet_id, userID as user_id, totalBalance as balance, 'Crypto' as currency
            FROM EWallets
            WHERE userID = %s
        """, (user_id, user_id))
        wallets = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(wallets)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Transaction History Endpoint
@app.route('/api/transactions/history', methods=['GET'])
def get_transaction_history():
    user_id = request.args.get('userId')
    limit = request.args.get('limit', 10)
    offset = request.args.get('offset', 0)
    if not user_id:
        return jsonify({"error": "userId parameter is required"}), 400
    
    try:
        connection = get_db_connection()
        cursor = connection.cursor(cursor_factory=RealDictCursor)
        cursor.execute("""
            SELECT t.transactionID, t.sourceWalletID as fromUserId, t.destinationWalletID as toUserId, t.volume as amount, c.symbol as currency, 'completed' as status, t.timestamp
            FROM Transactions t
            JOIN EWallets e ON t.sourceWalletID = e.walletAddress OR t.destinationWalletID = e.walletAddress
            JOIN CryptoCurrencies c ON t.cryptoID = c.currencyID
            WHERE e.userID = %s
            ORDER BY t.timestamp DESC
            LIMIT %s OFFSET %s
        """, (user_id, limit, offset))
        transactions = cursor.fetchall()
        cursor.close()
        connection.close()
        return jsonify(transactions)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Transfer Money Endpoint
@app.route('/api/transactions', methods=['POST'])
def transfer_money():
    data = request.get_json()
    required_fields = ['fromUserId', 'toUserId', 'amount', 'currency']
    if not all(field in data for field in required_fields):
        return jsonify({"error": "Missing required fields"}), 400
    
    from_user_id = data['fromUserId']
    to_user_id = data['toUserId']
    amount = data['amount']
    currency = data['currency']

    try:
        connection = get_db_connection()
        cursor = connection.cursor()
        cursor.execute("""
            INSERT INTO Transactions (sourceWalletID, destinationWalletID, cryptoID, volume, timestamp)
            VALUES (
                (SELECT walletAddress FROM EWallets WHERE userID = %s AND cryptoID = (SELECT currencyID FROM CryptoCurrencies WHERE symbol = %s)),
                (SELECT walletAddress FROM EWallets WHERE userID = %s AND cryptoID = (SELECT currencyID FROM CryptoCurrencies WHERE symbol = %s)),
                (SELECT currencyID FROM CryptoCurrencies WHERE symbol = %s), %s, now()
            )
            RETURNING transactionID
        """, (from_user_id, currency, to_user_id, currency, currency, amount))
        transaction_id = cursor.fetchone()[0]
        connection.commit()
        cursor.close()
        connection.close()
        return jsonify({"transactionID": transaction_id, "status": "success", "message": "Transaction completed successfully"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    app.run(debug=True)