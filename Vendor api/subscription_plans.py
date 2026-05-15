from flask import Blueprint, request, jsonify
import mysql.connector
from mysql.connector import Error
import datetime

import uuid as uuid_lib

# Create a Blueprint for subscription-related routes
subscription_bp = Blueprint('subscription', __name__)

# Database configuration (should ideally be shared via a common config)
db_config = {
    'host': 'localhost',
    'database': 'vendor_db',
    'user': 'root',
    'password': ''
}

def get_db_connection():
    try:
        connection = mysql.connector.connect(**db_config)
        if connection.is_connected():
            return connection
    except Error as e:
        print(f"Error connecting to MySQL (Subscription): {e}")
    return None

@subscription_bp.route('/subscription-plans', methods=['GET'])
def get_subscription_plans():
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute("SELECT * FROM subscription_plans WHERE isEnable = TRUE")
        plans = cursor.fetchall()
        
        for plan in plans:
            # Format Decimal and Features for JSON
            plan['price'] = str(plan['price'])
            plan['itemLimit'] = str(plan['itemLimit'])
            plan['orderLimit'] = str(plan['orderLimit'])
            plan['expiryDay'] = str(plan['expiryDay'])

            plan['features'] = {
                'chat': True,
                'qrCodeGenerate': True,
                'restaurantMobileApp': True
            }
            
        return jsonify({
            "success": True,
            "data": plans
        }), 200
    except Error as e:
        print(f"🔥 Get Plans Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@subscription_bp.route('/subscribe', methods=['POST'])
def subscribe():
    data = request.get_json()
    user_id = data.get('userId')
    plan_id = data.get('planId')
    payment_type = data.get('paymentType', 'free')
    transaction_id_from_client = data.get('transactionId')
    payment_status = data.get('paymentStatus', 'success')
    amount = data.get('amount')

    if not user_id or not plan_id:
        return jsonify({"success": False, "error": "User ID and Plan ID are required"}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        
        cursor.execute("SELECT * FROM subscription_plans WHERE id = %s", (plan_id,))
        plan = cursor.fetchone()
        if not plan:
            return jsonify({"success": False, "error": "Plan not found"}), 404

        expiry_days = int(plan['expiryDay'])
        if expiry_days == -1:
            expiry_date = None
        else:
            expiry_date = datetime.datetime.now() + datetime.timedelta(days=expiry_days)
        
        # Update User
        cursor.execute("UPDATE users SET subscriptionPlanId = %s, subscriptionExpiryDate = %s WHERE id = %s", 
                       (plan_id, expiry_date, user_id))
        
        # Insert History
        history_id = str(uuid_lib.uuid4())
        
        # Use provided transaction ID if available, otherwise generate one
        final_transaction_id = transaction_id_from_client if transaction_id_from_client else str(uuid_lib.uuid4())
        
        cursor.execute("""INSERT INTO subscription_history 
                          (id, user_id, plan_id, payment_type, amount, expiry_date, transaction_id, status) 
                          VALUES (%s, %s, %s, %s, %s, %s, %s, %s)""",
                       (history_id, user_id, plan_id, payment_type, amount if amount else plan['price'], expiry_date, final_transaction_id, payment_status))
        
        # Insert Wallet Transaction
        wallet_txn_id = str(uuid_lib.uuid4())
        cursor.execute("""INSERT INTO wallet_transactions 
                          (id, user_id, amount, payment_method, is_topup, subscription_id, payment_status, note, transaction_id) 
                          VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""",
                       (wallet_txn_id, user_id, amount if amount else plan['price'], payment_type, False, history_id, payment_status, f"Subscribed to {plan['name']}", final_transaction_id))

        connection.commit()

        return jsonify({"success": True, "message": "Subscribed successfully"}), 200
    except Error as e:
        print(f"🔥 Subscribe Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@subscription_bp.route('/subscription-history/<user_id>', methods=['GET'])
def get_subscription_history(user_id):
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        # Join with plans to get plan details
        query = """
            SELECT sh.*, sp.name as plan_name, sp.description as plan_description, 
                   sp.price as plan_price, sp.expiryDay as plan_expiryDay, sp.itemLimit, sp.orderLimit
            FROM subscription_history sh
            JOIN subscription_plans sp ON sh.plan_id = sp.id
            WHERE sh.user_id = %s
            ORDER BY sh.createdAt DESC
        """
        cursor.execute(query, (user_id,))
        history = cursor.fetchall()
        
        formatted_history = []
        for item in history:
            # Format to match SubscriptionHistoryModel.fromJson
            expiry_date_str = item['expiry_date'].strftime('%Y-%m-%d %H:%M:%S') if item['expiry_date'] else None
            created_at_str = item['createdAt'].strftime('%Y-%m-%d %H:%M:%S') if item['createdAt'] else None
            
            plan_data = {
                "id": item['plan_id'],
                "name": item['plan_name'],
                "description": item['plan_description'],
                "price": str(item['plan_price']),
                "expiryDay": str(item['plan_expiryDay']),
                "itemLimit": str(item['itemLimit']),
                "orderLimit": str(item['orderLimit']),
                "features": {
                    "chat": True,
                    "qrCodeGenerate": True,
                    "restaurantMobileApp": True
                }
            }
            
            formatted_history.append({
                "id": item['id'],
                "user_id": item['user_id'],
                "expiry_date": expiry_date_str,
                "createdAt": created_at_str,
                "payment_type": item['payment_type'],
                "subscription_plan": plan_data
            })
            
        return jsonify({
            "success": True,
            "data": formatted_history
        }), 200
    except Error as e:
        print(f"🔥 Get History Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()
