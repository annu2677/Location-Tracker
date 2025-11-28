// Configuration
const CONFIG = {
    API_BASE_URL: 'http://localhost:5000/api',
    MAP_DEFAULT_LAT: 51.505,
    MAP_DEFAULT_LON: -0.09,
    MAP_DEFAULT_ZOOM: 13
};

// Initialize map
let map;
let marker;
let currentLat, currentLon;

document.addEventListener('DOMContentLoaded', function() {
    initializeMap();
    setupEventListeners();
});

function initializeMap() {
    map = L.map('map').setView([CONFIG.MAP_DEFAULT_LAT, CONFIG.MAP_DEFAULT_LON], CONFIG.MAP_DEFAULT_ZOOM);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
        maxZoom: 19
    }).addTo(map);

    // Load from URL params (for shared links)
    loadLocationFromURL();
}

function setupEventListeners() {
    document.getElementById('getLocationBtn').addEventListener('click', getLocation);
    document.getElementById('shareLocationBtn').addEventListener('click', shareLocation);
}

function getLocation() {
    if (navigator.geolocation) {
        showInfo('Getting your location...', 'info');
        navigator.geolocation.getCurrentPosition(showPosition, showError, {
            enableHighAccuracy: true,
            timeout: 5000,
            maximumAge: 0
        });
    } else {
        showInfo('Geolocation is not supported by your browser.', 'error');
    }
}

function showPosition(position) {
    currentLat = position.coords.latitude;
    currentLon = position.coords.longitude;
    const accuracy = position.coords.accuracy;

    map.setView([currentLat, currentLon], 15);
    
    if (marker) {
        marker.setLatLng([currentLat, currentLon]);
    } else {
        marker = L.marker([currentLat, currentLon]).addTo(map);
    }

    const infoText = `
        <span class="info-label">Your Location:</span><br>
        Latitude: ${currentLat.toFixed(6)}<br>
        Longitude: ${currentLon.toFixed(6)}<br>
        Accuracy: ±${accuracy.toFixed(0)} meters
    `;
    showInfo(infoText, 'success');
}

function showError(error) {
    const messages = {
        1: 'Permission denied. Please enable location access.',
        2: 'Position unavailable. Please try again.',
        3: 'Request timed out. Please try again.'
    };
    showInfo(messages[error.code] || 'Unknown error occurred.', 'error');
}

function shareLocation() {
    if (!currentLat || !currentLon) {
        showInfo('Please get your location first!', 'error');
        return;
    }

    const link = `${window.location.origin}${window.location.pathname}?lat=${currentLat}&lon=${currentLon}`;
    
    navigator.clipboard.writeText(link).then(() => {
        showInfo('Location link copied to clipboard! Share with family.', 'success');
    }).catch(() => {
        // Fallback if clipboard API fails
        const textArea = document.createElement('textarea');
        textArea.value = link;
        document.body.appendChild(textArea);
        textArea.select();
        document.execCommand('copy');
        document.body.removeChild(textArea);
        showInfo('Location link copied to clipboard! Share with family.', 'success');
    });
}

function loadLocationFromURL() {
    const urlParams = new URLSearchParams(window.location.search);
    const lat = urlParams.get('lat');
    const lon = urlParams.get('lon');
    
    if (lat && lon) {
        currentLat = parseFloat(lat);
        currentLon = parseFloat(lon);
        map.setView([currentLat, currentLon], 15);
        marker = L.marker([currentLat, currentLon]).addTo(map);
        showInfo(
            `<span class="info-label">Shared Location:</span><br>
            Latitude: ${currentLat.toFixed(6)}<br>
            Longitude: ${currentLon.toFixed(6)}`,
            'success'
        );
    }
}

function showInfo(message, type = 'info') {
    const infoDiv = document.getElementById('info');
    infoDiv.innerHTML = message;
    infoDiv.className = type;
}
