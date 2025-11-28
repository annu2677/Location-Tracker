# Family Safety Location Tracker

A web application for tracking and sharing family member locations safely with consent.

## Project Structure

```
Location/
├── frontend/              # Frontend application
│   ├── index.html        # Main HTML file
│   ├── styles.css        # Styling
│   ├── app.js            # Application logic
├── backend/              # Backend API server
│   ├── app.py            # Flask application
│   └── requirements.txt   # Python dependencies
├── .env                  # Environment variables (local)
├── .env.example          # Environment variables template
└── README.md             # This file
```

## Setup Instructions

### Prerequisites
- Python 3.8+
- Node.js (optional, for frontend development)
- Git

### Backend Setup

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Create a virtual environment:
   ```bash
   python -m venv venv
   ```

3. Activate the virtual environment:
   - **Windows:**
     ```bash
     venv\Scripts\activate
     ```
   - **macOS/Linux:**
     ```bash
     source venv/bin/activate
     ```

4. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```

5. Run the backend server:
   ```bash
   python app.py
   ```
   The backend will start on `http://localhost:5000`

### Frontend Setup

1. Navigate to the frontend directory:
   ```bash
   cd frontend
   ```

2. Start a local web server:
   - **Using Python 3:**
     ```bash
     python -m http.server 3000
     ```
   - **Using Node.js (http-server):**
     ```bash
     npx http-server -p 3000
     ```

3. Open your browser and navigate to:
   ```
   http://localhost:3000
   ```

## Environment Variables

The `.env` file contains configuration for both frontend and backend:

- `FRONTEND_PORT`: Port for frontend server (default: 3000)
- `BACKEND_PORT`: Port for backend API (default: 5000)
- `API_BASE_URL`: Backend API URL
- `MAP_DEFAULT_LAT/LON`: Default map center coordinates
- `APP_ENV`: Application environment (development/production)

## Features

- **Get Location**: Retrieve your current GPS location
- **Share Location**: Generate a shareable link with your location
- **View Shared Locations**: View locations shared by family members
- **Interactive Map**: Visual representation using Leaflet.js and OpenStreetMap

## API Endpoints

### Health Check
- `GET /api/health` - Check backend health status

### Location Management
- `POST /api/location` - Save a location
- `GET /api/location/<user_id>` - Get a user's location
- `GET /api/locations` - Get all locations
- `DELETE /api/location/<user_id>` - Delete a location

## Privacy & Security

- Locations are only shared with explicit user consent
- Use HTTPS in production
- Consider implementing authentication for production use
- Store locations in a secure database instead of memory

## Browser Compatibility

- Chrome/Chromium 50+
- Firefox 45+
- Safari 10+
- Edge 12+

## Troubleshooting

### Geolocation not working
- Ensure HTTPS is used (or localhost for testing)
- Check browser permissions for location access
- Verify geolocation is enabled in browser settings

### CORS errors
- Backend CORS is enabled for all origins in development
- Restrict origins in production for security

### Map not loading
- Check internet connection (requires OpenStreetMap tiles)
- Verify Leaflet.js CDN is accessible

## Future Enhancements

- User authentication and authorization
- Database integration for persistent storage
- Real-time location updates using WebSockets
- Family group management
- Location history tracking
- Geofencing alerts

## License

MIT License - Feel free to use this project for personal or commercial purposes.

## Support

For issues or questions, please create an issue in the repository.
