from flask import Flask, send_from_directory
from flask_cors import CORS
from auth import auth_bp
from subscription_plans import subscription_bp
from vendor import vendor_bp
from products import products_bp
import os

app = Flask(__name__)
CORS(app)

# Ensure upload directory exists
UPLOAD_FOLDER = 'uploads'
if not os.path.exists(UPLOAD_FOLDER):
    os.makedirs(UPLOAD_FOLDER)

# Register Blueprints with the /api/v1 prefix
app.register_blueprint(auth_bp, url_prefix='/api/v1')
app.register_blueprint(subscription_bp, url_prefix='/api/v1')
app.register_blueprint(vendor_bp, url_prefix='/api/v1')
app.register_blueprint(products_bp, url_prefix='/api/v1')

@app.route('/uploads/<filename>')
def uploaded_file(filename):
    return send_from_directory(UPLOAD_FOLDER, filename)

if __name__ == '__main__':
    print("Starting Vendor App Unified Server on http://0.0.0.0:5000")
    app.run(host='0.0.0.0', port=5000, debug=True)
