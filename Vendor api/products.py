from flask import Blueprint, request, jsonify
import mysql.connector
from mysql.connector import Error
import uuid as uuid_lib
import json

products_bp = Blueprint('products', __name__)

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
        print(f"Error connecting to MySQL (Products): {e}")
    return None

@products_bp.route('/vendor-products', methods=['GET'])
def get_vendor_products():
    vendor_id = request.args.get('vendor_id')
    start_time = request.args.get('start_time')
    
    if not vendor_id:
        return jsonify({"success": False, "error": "Vendor ID is required"}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        query = "SELECT * FROM products WHERE vendorID = %s"
        params = [vendor_id]
        
        if start_time:
            query += " AND createdAt >= %s"
            params.append(start_time)
            
        cursor.execute(query, tuple(params))
        products = cursor.fetchall()
        
        for product in products:
            # Parse JSON strings
            product['photos'] = json.loads(product['photos']) if product['photos'] else []
            product['itemAttribute'] = json.loads(product['itemAttribute']) if product['itemAttribute'] else None
            product['addOnsTitle'] = json.loads(product['addOnsTitle']) if product['addOnsTitle'] else []
            product['addOnsPrice'] = json.loads(product['addOnsPrice']) if product['addOnsPrice'] else []
            product['productSpecification'] = json.loads(product['productSpecification']) if product['productSpecification'] else {}
            product['taxSetting'] = json.loads(product['taxSetting']) if product['taxSetting'] else []
            product['price'] = str(product['price'])
            product['disPrice'] = str(product['disPrice'])

        return jsonify({"success": True, "data": products}), 200
    except Error as e:
        print(f"🔥 Get Vendor Products Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()

@products_bp.route('/update-product', methods=['POST'])
def update_product():
    data = request.get_json()
    product_id = data.get('id')
    vendor_id = data.get('vendorID')
    
    if not vendor_id:
        return jsonify({"success": False, "error": "Vendor ID is required"}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"success": False, "error": "Database connection failed"}), 500

    cursor = None
    try:
        cursor = connection.cursor(dictionary=True)
        
        # Check Subscription Limits if adding a new product
        if not product_id:
            # Get User/Vendor Subscription
            cursor.execute("""
                SELECT u.id, sp.itemLimit 
                FROM vendors v
                JOIN users u ON v.author = u.id
                JOIN subscription_plans sp ON u.subscriptionPlanId = sp.id
                WHERE v.id = %s
            """, (vendor_id,))
            sub_info = cursor.fetchone()
            
            if sub_info:
                item_limit = int(sub_info['itemLimit'])
                if item_limit != -1:
                    cursor.execute("SELECT COUNT(*) as count FROM products WHERE vendorID = %s", (vendor_id,))
                    current_count = cursor.fetchone()['count']
                    if current_count >= item_limit:
                        return jsonify({"success": False, "error": "Product limit reached for this shop"}), 403
            else:
                return jsonify({"success": False, "error": "Active subscription required"}), 403

        # Prepare fields
        name = data.get('name')
        description = data.get('description')
        price = data.get('price')
        disPrice = data.get('disPrice', 0)
        quantity = data.get('quantity', 0)
        photo = data.get('photo')
        photos = json.dumps(data.get('photos', []))
        publish = data.get('publish', True)
        veg = data.get('veg', True)
        nonveg = data.get('nonveg', False)
        calories = data.get('calories', 0)
        grams = data.get('grams', 0)
        proteins = data.get('proteins', 0)
        fats = data.get('fats', 0)
        takeawayOption = data.get('takeawayOption', False)
        itemAttribute = json.dumps(data.get('itemAttribute')) if data.get('itemAttribute') else None
        addOnsTitle = json.dumps(data.get('addOnsTitle', []))
        addOnsPrice = json.dumps(data.get('addOnsPrice', []))
        productSpecification = json.dumps(data.get('productSpecification', {}))
        taxSetting = json.dumps(data.get('taxSetting', []))
        categoryID = data.get('categoryID')

        if product_id:
            # Update
            query = """UPDATE products SET 
                       name=%s, description=%s, price=%s, disPrice=%s, quantity=%s, 
                       photo=%s, photos=%s, publish=%s, veg=%s, nonveg=%s, 
                       calories=%s, grams=%s, proteins=%s, fats=%s, takeawayOption=%s, 
                       itemAttribute=%s, addOnsTitle=%s, addOnsPrice=%s, productSpecification=%s, 
                       taxSetting=%s, categoryID=%s
                       WHERE id=%s"""
            cursor.execute(query, (name, description, price, disPrice, quantity, 
                                   photo, photos, publish, veg, nonveg, 
                                   calories, grams, proteins, fats, takeawayOption, 
                                   itemAttribute, addOnsTitle, addOnsPrice, productSpecification, 
                                   taxSetting, categoryID, product_id))
        else:
            # Insert
            product_id = str(uuid_lib.uuid4())
            query = """INSERT INTO products 
                       (id, vendorID, categoryID, name, description, price, disPrice, quantity, 
                        photo, photos, publish, veg, nonveg, calories, grams, proteins, fats, 
                        takeawayOption, itemAttribute, addOnsTitle, addOnsPrice, productSpecification, taxSetting) 
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)"""
            cursor.execute(query, (product_id, vendor_id, categoryID, name, description, price, disPrice, quantity, 
                                   photo, photos, publish, veg, nonveg, calories, grams, proteins, fats, 
                                   takeawayOption, itemAttribute, addOnsTitle, addOnsPrice, productSpecification, taxSetting))

        connection.commit()
        return jsonify({"success": True, "message": "Product saved successfully", "data": {"id": product_id}}), 200
    except Error as e:
        print(f"🔥 Update Product Error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
    finally:
        if connection and connection.is_connected():
            if cursor:
                cursor.close()
            connection.close()
