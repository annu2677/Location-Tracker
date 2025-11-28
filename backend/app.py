import os
from flask import Flask, jsonify, request
from flask_cors import CORS
from dotenv import load_dotenv
from datetime import datetime

# Load environment variables
load_dotenv(os.path.join(os.path.dirname(__file__), '..', '.env'))

app = Flask(__name__)
CORS(app)

# Configuration
app.config['ENV'] = os.getenv('APP_ENV', 'development')
BACKEND_PORT = int(os.getenv('BACKEND_PORT', 5000))
BACKEND_HOST = os.getenv('BACKEND_HOST', 'localhost')

# In-memory storage for locations (replace with database in production)
locations_store = {}

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.now().isoformat(),
        'app': os.getenv('APP_NAME', 'Family Safety Location Tracker')
    }), 200

@app.route('/api/location', methods=['POST'])
def save_location():
    """Save a user's location"""
    try:
        data = request.get_json()
        
        if not data or 'latitude' not in data or 'longitude' not in data:
            return jsonify({'error': 'Missing latitude or longitude'}), 400
        
        user_id = data.get('user_id', 'anonymous')
        
        location_data = {
            'latitude': data['latitude'],
            'longitude': data['longitude'],
            'accuracy': data.get('accuracy', 0),
            'timestamp': datetime.now().isoformat(),
            'user_id': user_id
        }
        
        locations_store[user_id] = location_data
        
        return jsonify({
            'message': 'Location saved successfully',
            'data': location_data
        }), 201
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/api/location/<user_id>', methods=['GET'])
def get_location(user_id):
    """Get a user's last saved location"""
    if user_id not in locations_store:
        return jsonify({'error': 'Location not found'}), 404
    
    return jsonify(locations_store[user_id]), 200

@app.route('/api/locations', methods=['GET'])
def get_all_locations():
    """Get all saved locations"""
    return jsonify(list(locations_store.values())), 200

@app.route('/api/location/<user_id>', methods=['DELETE'])
def delete_location(user_id):
    """Delete a user's location"""
    if user_id not in locations_store:
        return jsonify({'error': 'Location not found'}), 404
    
    del locations_store[user_id]
    return jsonify({'message': 'Location deleted successfully'}), 200

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors"""
    return jsonify({'error': 'Endpoint not found'}), 404

@app.errorhandler(500)
def internal_error(error):
    """Handle 500 errors"""
    return jsonify({'error': 'Internal server error'}), 500

if __name__ == '__main__':
    print(f"Starting {os.getenv('APP_NAME', 'Family Safety Location Tracker')}")
    print(f"Environment: {app.config['ENV']}")
    print(f"Server running on http://{BACKEND_HOST}:{BACKEND_PORT}")
    app.run(host=BACKEND_HOST, port=BACKEND_PORT, debug=(app.config['ENV'] == 'development'))
