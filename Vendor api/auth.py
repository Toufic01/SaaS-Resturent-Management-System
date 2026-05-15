from flask import Blueprint, request, jsonify
import mysql.connector
from mysql.connector import Error
import uuid
import hashlib
import os
from werkzeug.utils import secure_filename

# Create a Blueprint for Auth-related routes
auth_bp = Blueprint('auth', __name__)

# Database configuration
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
        print(f"Error connecting to MySQL (Auth): {e}")
    return None

def hash_password(password):
    return hashlib.sha256(password.encode()).hexdigest()

@auth_bp.route('/signup', methods=['POST'])
def signup():
    data = request.get_json()
    print(f"📥 Signup Request Data: {data}")
    
    if not data:
        print("❌ 400: No data provided")
        return jsonify({"success": False, "error": "No data provided"}), 400

    required_fields = ['firstName', 'lastName', 'email', 'password', 'phoneNumber']
    for field in required_fields:
        if field not in data or not data[field]:
            print(f"❌ 400: Missing field '{field}'")
            return jsonify({"success": False, "error": f"Field '{field}' is required"}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        
        # Check if email exists
        cursor.execute("SELECT id FROM users WHERE email = %s", (data['email'],))
        if cursor.fetchone():
            print(f"❌ 400: Email {data['email']} already registered")
            return jsonify({"success": False, "error": "Email already registered"}), 400

        user_id = str(uuid.uuid4())
        hashed_pw = hash_password(data['password'])
        
        sql = """INSERT INTO users 
                 (id, firstName, lastName, profilePictureURL, email, password, phoneNumber, countryCode, role, appIdentifier) 
                 VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)"""
        
        params = (
            user_id,
            data.get('firstName'),
            data.get('lastName'),
            data.get('profilePictureURL', ''),
            data.get('email'),
            hashed_pw,
            data.get('phoneNumber'),
            data.get('countryCode', ''),
            data.get('role', 'vendor'),
            data.get('appIdentifier', 'unknown')
        )
        
        cursor.execute(sql, params)
        connection.commit()
        
        # Fetch user data (using * to be safe)
        cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
        user_data = cursor.fetchone()
        
        # Remove password and format non-serializable types
        if user_data:
            if 'password' in user_data:
                del user_data['password']
            if 'createdAt' in user_data and user_data['createdAt']:
                user_data['createdAt'] = user_data['createdAt'].strftime('%Y-%m-%d %H:%M:%S')
            if 'subscriptionExpiryDate' in user_data and user_data['subscriptionExpiryDate']:
                user_data['subscriptionExpiryDate'] = user_data['subscriptionExpiryDate'].strftime('%Y-%m-%d %H:%M:%S')
            
            # Default active to True if not in database yet
            if 'active' not in user_data:
                user_data['active'] = True
            
        return jsonify({
            "success": True,
            "data": user_data
        }), 200

    except Error as e:
        print(f"🔥 Signup Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@auth_bp.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    print(f"📥 Login Request Data: {data}")
    
    if not data or 'email' not in data or 'password' not in data:
        return jsonify({"success": False, "error": "Email and password are required"}), 400

    email = data['email'].lower().strip()
    password = data['password']

    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        
        # Check user exists
        cursor.execute("SELECT * FROM users WHERE email = %s", (email,))
        user_data = cursor.fetchone()
        
        if not user_data:
            return jsonify({"success": False, "error": "User not found"}), 404

        # Verify password
        if user_data['password'] != hash_password(password):
            return jsonify({"success": False, "error": "Invalid password"}), 401

        # Format for response
        if 'password' in user_data:
            del user_data['password']
        
        if 'createdAt' in user_data and user_data['createdAt']:
            user_data['createdAt'] = user_data['createdAt'].strftime('%Y-%m-%d %H:%M:%S')
        if 'subscriptionExpiryDate' in user_data and user_data['subscriptionExpiryDate']:
            user_data['subscriptionExpiryDate'] = user_data['subscriptionExpiryDate'].strftime('%Y-%m-%d %H:%M:%S')
            
        # Default active to True if not in database yet
        if 'active' not in user_data:
            user_data['active'] = True
        elif user_data['active'] is None:
            user_data['active'] = True

        return jsonify({
            "success": True,
            "data": user_data
        }), 200
    except Error as e:
        print(f"🔥 Login Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@auth_bp.route('/settings/active-currency', methods=['GET'])
def get_active_currency():
    return jsonify({
        "success": True,
        "data": {
            "id": "1",
            "code": "USD",
            "decimalDigits": 2,
            "enable": True,
            "name": "US Dollar",
            "symbol": "$",
            "symbolAtRight": False
        }
    }), 200

@auth_bp.route('/settings/global', methods=['GET'])
def get_global_settings():
    return jsonify({
        "success": True,
        "data": {
            "placeHolderImage": {"image": ""},
            "globalSettings": {
                "defaultCountryCode": "US",
                "apiBaseUrl": "http://10.0.2.2:5000/api/v1"
            },
            "restaurant": {
                "isEmployeeManagement": True,
                "auto_approve_restaurant": True,
                "subscription_model": True # Enable subscription model to show the screen
            }
        }
    }), 200

@auth_bp.route('/upload', methods=['POST'])
def upload_file():
    if 'file' not in request.files:
        return jsonify({"success": False, "error": "No file part"}), 400
    file = request.files['file']
    if file.filename == '':
        return jsonify({"success": False, "error": "No selected file"}), 400
    if file:
        filename = secure_filename(str(uuid.uuid4()) + "_" + file.filename)
        # Using a relative path 'uploads' which was created in main.py
        file.save(os.path.join('uploads', filename))
        # Construct the full URL
        # For production this should be your domain, for local it's the base URL
        # We can try to get it from request.host_url
        file_url = f"{request.host_url}uploads/{filename}"
        return jsonify({"success": True, "url": file_url}), 200

@auth_bp.route('/users/<user_id>', methods=['GET'])
def get_user(user_id):
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        # Join with subscription_plans to get the plan details
        query = """
            SELECT u.*, sp.id as sp_id, sp.name as sp_name, sp.description as sp_description, 
                   sp.price as sp_price, sp.expiryDay as sp_expiryDay, sp.itemLimit, sp.orderLimit, sp.isEnable as sp_isEnable
            FROM users u
            LEFT JOIN subscription_plans sp ON u.subscriptionPlanId = sp.id
            WHERE u.id = %s
        """
        cursor.execute(query, (user_id,))
        row = cursor.fetchone()
        
        if not row:
            return jsonify({"success": False, "error": "User not found"}), 404
            
        # Separate user data and subscription plan data
        user_data = {}
        subscription_plan = None
        
        for key, value in row.items():
            if key.startswith('sp_') or key in ['itemLimit', 'orderLimit']:
                if row['sp_id']:
                    if not subscription_plan:
                        subscription_plan = {
                            "features": {
                                "chat": True,
                                "qrCodeGenerate": True,
                                "restaurantMobileApp": True
                            }
                        }
                    
                    if key == 'sp_id': subscription_plan['id'] = str(value) if value else None
                    elif key == 'sp_name': subscription_plan['name'] = str(value) if value else None
                    elif key == 'sp_description': subscription_plan['description'] = str(value) if value else None
                    elif key == 'sp_price': subscription_plan['price'] = str(value) if value else "0"
                    elif key == 'sp_expiryDay': subscription_plan['expiryDay'] = str(value) if value else "0"
                    elif key == 'sp_isEnable': subscription_plan['isEnable'] = bool(value)
                    elif key == 'itemLimit': subscription_plan['itemLimit'] = str(value) if value else "0"
                    elif key == 'orderLimit': subscription_plan['orderLimit'] = str(value) if value else "0"
            else:
                user_data[key] = value
                
        if 'password' in user_data:
            del user_data['password']
        
        if 'createdAt' in user_data and user_data['createdAt']:
            user_data['createdAt'] = user_data['createdAt'].strftime('%Y-%m-%d %H:%M:%S')
        if 'subscriptionExpiryDate' in user_data and user_data['subscriptionExpiryDate']:
            user_data['subscriptionExpiryDate'] = user_data['subscriptionExpiryDate'].strftime('%Y-%m-%d %H:%M:%S')
            
        user_data['subscription_plan'] = subscription_plan
            
        return jsonify({
            "success": True,
            "data": user_data
        }), 200
    except Error as e:
        print(f"🔥 Get User Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()
