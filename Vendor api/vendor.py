from flask import Blueprint, request, jsonify
import mysql.connector
from mysql.connector import Error
import uuid as uuid_lib
import json

vendor_bp = Blueprint('vendor', __name__)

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
        print(f"Error connecting to MySQL (Vendor): {e}")
    return None

@vendor_bp.route('/vendors', methods=['POST'])
def save_vendor():
    data = request.get_json()
    vendor_id = data.get('id')
    author_id = data.get('author')
    
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        
        # Check if user has an active subscription and shop limit
        cursor.execute("""
            SELECT u.subscriptionPlanId, sp.orderLimit as shopLimit 
            FROM users u 
            LEFT JOIN subscription_plans sp ON u.subscriptionPlanId = sp.id 
            WHERE u.id = %s
        """, (author_id,))
        user = cursor.fetchone()
        
        if not user or not user['subscriptionPlanId']:
            return jsonify({"success": False, "error": "Active subscription required to add a store"}), 403

        # Enforce Shop Limit if creating a new vendor
        if not vendor_id:
            shop_limit = int(user['shopLimit'])
            if shop_limit != -1:
                cursor.execute("SELECT COUNT(*) as count FROM vendors WHERE author = %s", (author_id,))
                current_shops = cursor.fetchone()['count']
                if current_shops >= shop_limit:
                    return jsonify({"success": False, "error": "Shop limit reached for your subscription plan"}), 403

        # Prepare data for insertion/update
        # Note: In a real app, you'd have a 'vendors' table with matching columns
        # For now, we'll store complex objects as JSON strings or use a flattened structure
        
        title = data.get('title')
        description = data.get('description')
        location = data.get('location')
        latitude = data.get('latitude')
        longitude = data.get('longitude')
        phonenumber = data.get('phonenumber')
        category_ids = json.dumps(data.get('categoryID', []))
        photos = json.dumps(data.get('photos', []))
        zone_id = data.get('zoneId')
        
        if vendor_id:
            # Update existing
            query = """UPDATE vendors SET 
                       title=%s, description=%s, location=%s, latitude=%s, longitude=%s, 
                       phonenumber=%s, categoryID=%s, photos=%s, zoneId=%s 
                       WHERE id=%s"""
            cursor.execute(query, (title, description, location, latitude, longitude, 
                                   phonenumber, category_ids, photos, zone_id, vendor_id))
        else:
            # Create new
            vendor_id = str(uuid_lib.uuid4())
            query = """INSERT INTO vendors 
                       (id, author, title, description, location, latitude, longitude, 
                        phonenumber, categoryID, photos, zoneId) 
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)"""
            cursor.execute(query, (vendor_id, author_id, title, description, location, 
                                   latitude, longitude, phonenumber, category_ids, photos, zone_id))
            
            # Update user's vendorID
            cursor.execute("UPDATE users SET vendorID = %s WHERE id = %s", (vendor_id, author_id))

        connection.commit()
        
        return jsonify({
            "success": True, 
            "message": "Vendor saved successfully",
            "data": {"id": vendor_id}
        }), 200
    except Error as e:
        print(f"🔥 Save Vendor Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@vendor_bp.route('/vendors/<vendor_id>', methods=['GET'])
def get_vendor(vendor_id):
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        # Join with users and subscription_plans to get full info
        query = """
            SELECT v.*, u.subscriptionPlanId, u.subscriptionExpiryDate,
                   sp.id as sp_id, sp.name as sp_name, sp.description as sp_description, 
                   sp.price as sp_price, sp.expiryDay as sp_expiryDay, sp.itemLimit, sp.orderLimit, sp.isEnable as sp_isEnable
            FROM vendors v
            JOIN users u ON v.author = u.id
            LEFT JOIN subscription_plans sp ON u.subscriptionPlanId = sp.id
            WHERE v.id = %s
        """
        cursor.execute(query, (vendor_id,))
        row = cursor.fetchone()
        
        if row:
            # Parse JSON strings back to lists/objects
            row['categoryID'] = json.loads(row['categoryID']) if row['categoryID'] else []
            row['photos'] = json.loads(row['photos']) if row['photos'] else []
            
            # Format subscription plan
            subscription_plan = None
            if row['sp_id']:
                subscription_plan = {
                    "id": str(row['sp_id']),
                    "name": row['sp_name'],
                    "description": row['sp_description'],
                    "price": str(row['sp_price']),
                    "expiryDay": str(row['sp_expiryDay']),
                    "itemLimit": str(row['itemLimit']),
                    "orderLimit": str(row['orderLimit']),
                    "isEnable": bool(row['sp_isEnable']),
                    "features": {
                        "chat": True,
                        "qrCodeGenerate": True,
                        "restaurantMobileApp": True
                    }
                }
            
            row['subscription_plan'] = subscription_plan
            
            # Cleanup formatted fields
            if 'createdAt' in row and row['createdAt']:
                row['createdAt'] = row['createdAt'].strftime('%Y-%m-%d %H:%M:%S')
            if 'subscriptionExpiryDate' in row and row['subscriptionExpiryDate']:
                row['subscriptionExpiryDate'] = row['subscriptionExpiryDate'].strftime('%Y-%m-%d %H:%M:%S')

            return jsonify({
                "success": True,
                "data": row
            }), 200
        else:
            return jsonify({"success": False, "error": "Vendor not found"}), 404
    except Error as e:
        print(f"🔥 Get Vendor Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@vendor_bp.route('/vendor-categories', methods=['GET'])
def get_categories():
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute("SELECT * FROM vendor_categories")
        categories = cursor.fetchall()
        return jsonify({"success": True, "data": categories}), 200
    except Error as e:
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@vendor_bp.route('/zones', methods=['GET'])
def get_zones():
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute("SELECT * FROM zones")
        zones = cursor.fetchall()
        
        for zone in zones:
            # Parse area coordinates if stored as JSON
            zone['area'] = json.loads(zone['area']) if zone['area'] else []
            
        return jsonify({"success": True, "data": zones}), 200
    except Error as e:
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@vendor_bp.route('/settings/delivery', methods=['GET'])
def get_delivery_settings():
    # Mock or fetch from a settings table
    return jsonify({
        "success": True,
        "data": {
            "vendorCanModify": True,
            "deliveryChargesPerKm": 10,
            "minimumDeliveryCharges": 20,
            "minimumDeliveryChargesWithinKm": 5
        }
    }), 200

@vendor_bp.route('/vendor-orders/<vendor_id>', methods=['GET'])
def get_vendor_orders(vendor_id):
    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        # In a real app, you'd have an 'orders' table
        # For now, return an empty list or mock data
        return jsonify({"success": True, "data": []}), 200
    except Error as e:
        print(f"🔥 Get Orders Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()
