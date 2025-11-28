# Deployment Guide - Family Safety Location Tracker

This guide covers deploying your application to various platforms.

## Table of Contents
1. [Netlify (Frontend)](#netlify-frontend)
2. [Heroku (Backend)](#heroku-backend)
3. [AWS (Full Stack)](#aws-full-stack)
4. [Docker (Local/Cloud)](#docker-localcloud)
5. [Production Checklist](#production-checklist)

---

## Netlify (Frontend)

### Option 1: Deploy via Netlify CLI

1. **Install Netlify CLI:**
   ```bash
   npm install -g netlify-cli
   ```

2. **Login to Netlify:**
   ```bash
   netlify login
   ```

3. **Deploy from frontend folder:**
   ```bash
   cd frontend
   netlify deploy --prod
   ```

### Option 2: Deploy via GitHub

1. Push your code to GitHub
2. Connect your repository to Netlify
3. Set build settings:
   - **Base directory:** `frontend`
   - **Publish directory:** `frontend`
4. Netlify will auto-deploy on push

### Option 3: Drag & Drop

1. Go to [netlify.com](https://netlify.com)
2. Drag and drop the `frontend` folder
3. Your site will be live instantly

### Environment Variables in Netlify

1. Go to **Site settings → Build & deploy → Environment**
2. Add variables:
   ```
   REACT_APP_API_BASE_URL=https://your-backend-url.com/api
   ```

---

## Heroku (Backend)

### Prerequisites
- Heroku account
- Heroku CLI installed

### Deployment Steps

1. **Create Heroku app:**
   ```bash
   heroku create your-app-name
   ```

2. **Set environment variables:**
   ```bash
   heroku config:set BACKEND_PORT=5000
   heroku config:set APP_ENV=production
   heroku config:set FLASK_ENV=production
   ```

3. **Create Procfile in backend folder:**
   ```
   web: gunicorn app:app
   ```

4. **Update requirements.txt:**
   ```bash
   pip install gunicorn
   pip freeze > requirements.txt
   ```

5. **Deploy:**
   ```bash
   cd backend
   git init
   git add .
   git commit -m "Initial commit"
   git push heroku main
   ```

6. **View logs:**
   ```bash
   heroku logs --tail
   ```

### Update Frontend API URL

After deploying backend to Heroku, update `frontend/app.js`:
```javascript
const CONFIG = {
    API_BASE_URL: 'https://your-app-name.herokuapp.com/api',
    // ... other config
};
```

---

## AWS (Full Stack)

### Option 1: EC2 + S3

#### Frontend (S3 + CloudFront)

1. **Create S3 bucket:**
   ```bash
   aws s3 mb s3://your-bucket-name
   ```

2. **Upload frontend:**
   ```bash
   aws s3 sync frontend/ s3://your-bucket-name --delete
   ```

3. **Enable static website hosting:**
   - Go to S3 bucket → Properties → Static website hosting
   - Enable and set index document to `index.html`

4. **Create CloudFront distribution:**
   - Origin: S3 bucket
   - Default root object: `index.html`
   - Redirect HTTP to HTTPS

#### Backend (EC2)

1. **Launch EC2 instance:**
   - AMI: Ubuntu 22.04 LTS
   - Instance type: t2.micro (free tier)
   - Security group: Allow ports 22, 80, 443, 5000

2. **SSH into instance:**
   ```bash
   ssh -i your-key.pem ubuntu@your-instance-ip
   ```

3. **Install dependencies:**
   ```bash
   sudo apt update
   sudo apt install python3-pip python3-venv nginx
   ```

4. **Clone your repository:**
   ```bash
   git clone your-repo-url
   cd Location/backend
   ```

5. **Setup Python environment:**
   ```bash
   python3 -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   pip install gunicorn
   ```

6. **Create systemd service file:**
   ```bash
   sudo nano /etc/systemd/system/location-tracker.service
   ```
   
   Add:
   ```ini
   [Unit]
   Description=Family Safety Location Tracker
   After=network.target

   [Service]
   User=ubuntu
   WorkingDirectory=/home/ubuntu/Location/backend
   Environment="PATH=/home/ubuntu/Location/backend/venv/bin"
   ExecStart=/home/ubuntu/Location/backend/venv/bin/gunicorn -w 4 -b 0.0.0.0:5000 app:app

   [Install]
   WantedBy=multi-user.target
   ```

7. **Start service:**
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl start location-tracker
   sudo systemctl enable location-tracker
   ```

8. **Configure Nginx reverse proxy:**
   ```bash
   sudo nano /etc/nginx/sites-available/default
   ```
   
   Add:
   ```nginx
   server {
       listen 80;
       server_name your-domain.com;

       location / {
           proxy_pass http://127.0.0.1:5000;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
       }
   }
   ```

9. **Restart Nginx:**
   ```bash
   sudo systemctl restart nginx
   ```

---

## Docker (Local/Cloud)

### Create Dockerfile for Backend

Create `backend/Dockerfile`:
```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV FLASK_APP=app.py
ENV FLASK_ENV=production

EXPOSE 5000

CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]
```

### Create Dockerfile for Frontend

Create `frontend/Dockerfile`:
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY . .

EXPOSE 3000

CMD ["npx", "http-server", "-p", "3000"]
```

### Docker Compose

Create `docker-compose.yml` in root:
```yaml
version: '3.8'

services:
  backend:
    build: ./backend
    ports:
      - "5000:5000"
    environment:
      - FLASK_ENV=production
      - BACKEND_PORT=5000
    volumes:
      - ./.env:/app/.env

  frontend:
    build: ./frontend
    ports:
      - "3000:3000"
    depends_on:
      - backend
    environment:
      - REACT_APP_API_BASE_URL=http://backend:5000/api

volumes:
  backend_data:
```

### Run with Docker Compose

```bash
docker-compose up -d
```

### Deploy to Docker Hub

```bash
docker build -t your-username/location-tracker-backend ./backend
docker push your-username/location-tracker-backend
```

---

## Production Checklist

### Security
- [ ] Enable HTTPS/SSL certificates
- [ ] Set `APP_ENV=production`
- [ ] Remove debug mode from Flask
- [ ] Implement authentication
- [ ] Use environment variables for secrets
- [ ] Enable CORS only for your domain
- [ ] Implement rate limiting
- [ ] Add input validation

### Performance
- [ ] Enable caching headers
- [ ] Compress responses (gzip)
- [ ] Use CDN for static files
- [ ] Implement database instead of in-memory storage
- [ ] Add logging and monitoring
- [ ] Set up error tracking (Sentry)

### Database
- [ ] Replace in-memory storage with PostgreSQL/MongoDB
- [ ] Add database migrations
- [ ] Implement backup strategy
- [ ] Add indexes for queries

### Monitoring
- [ ] Set up uptime monitoring
- [ ] Configure error alerts
- [ ] Monitor API response times
- [ ] Track user analytics

### Deployment
- [ ] Set up CI/CD pipeline
- [ ] Automate testing
- [ ] Use environment-specific configs
- [ ] Plan rollback strategy

---

## Environment Variables for Production

Create `.env.production`:
```
# Frontend
FRONTEND_PORT=3000
FRONTEND_HOST=0.0.0.0

# Backend
BACKEND_PORT=5000
BACKEND_HOST=0.0.0.0

# API
API_BASE_URL=https://api.yourdomain.com

# Map
MAP_DEFAULT_LAT=51.505
MAP_DEFAULT_LON=-0.09
MAP_DEFAULT_ZOOM=13

# Application
APP_NAME=Family Safety Location Tracker
APP_ENV=production

# Database (when implemented)
DATABASE_URL=postgresql://user:password@host:5432/dbname

# Security
SECRET_KEY=your-secret-key-here
```

---

## Quick Deployment Summary

| Platform | Frontend | Backend | Cost | Difficulty |
|----------|----------|---------|------|------------|
| Netlify + Heroku | ⭐⭐ | ⭐⭐⭐ | Free/Paid | Easy |
| AWS | ⭐⭐⭐ | ⭐⭐⭐ | Free/Paid | Medium |
| Docker | ⭐⭐⭐ | ⭐⭐⭐ | Varies | Medium |
| DigitalOcean | ⭐⭐⭐ | ⭐⭐⭐ | $5+/mo | Easy |

---

## Troubleshooting

### CORS Errors
- Ensure backend CORS is configured for your frontend domain
- Check `Access-Control-Allow-Origin` header

### Geolocation Not Working
- Use HTTPS in production
- Ensure browser permissions are granted
- Check browser console for errors

### API Connection Issues
- Verify backend is running
- Check firewall rules
- Verify API_BASE_URL in frontend config

### Database Connection
- Check connection string
- Verify database is running
- Check credentials and permissions

---

## Support & Resources

- [Netlify Docs](https://docs.netlify.com)
- [Heroku Docs](https://devcenter.heroku.com)
- [AWS Docs](https://docs.aws.amazon.com)
- [Docker Docs](https://docs.docker.com)
- [Flask Deployment](https://flask.palletsprojects.com/deployment/)
