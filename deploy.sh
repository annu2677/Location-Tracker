#!/bin/bash

# Family Safety Location Tracker - Deployment Script
# This script helps deploy the application to various platforms

set -e

echo "================================"
echo "Family Safety Location Tracker"
echo "Deployment Script"
echo "================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Menu
show_menu() {
    echo "Select deployment option:"
    echo "1) Docker Compose (Local)"
    echo "2) Heroku (Backend)"
    echo "3) Netlify (Frontend)"
    echo "4) AWS EC2 (Full Stack)"
    echo "5) DigitalOcean (Full Stack)"
    echo "6) Exit"
    echo ""
    read -p "Enter choice [1-6]: " choice
}

# Docker Compose Deployment
deploy_docker() {
    echo -e "${YELLOW}Starting Docker Compose deployment...${NC}"
    
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
        return 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}Docker Compose is not installed. Please install Docker Compose first.${NC}"
        return 1
    fi
    
    echo "Building images..."
    docker-compose build
    
    echo "Starting services..."
    docker-compose up -d
    
    echo -e "${GREEN}✓ Docker Compose deployment successful!${NC}"
    echo "Frontend: http://localhost:3000"
    echo "Backend: http://localhost:5000"
    echo ""
    echo "View logs: docker-compose logs -f"
    echo "Stop services: docker-compose down"
}

# Heroku Deployment
deploy_heroku() {
    echo -e "${YELLOW}Starting Heroku deployment...${NC}"
    
    if ! command -v heroku &> /dev/null; then
        echo -e "${RED}Heroku CLI is not installed. Please install it first.${NC}"
        echo "Visit: https://devcenter.heroku.com/articles/heroku-cli"
        return 1
    fi
    
    read -p "Enter your Heroku app name: " app_name
    
    if [ -z "$app_name" ]; then
        echo -e "${RED}App name cannot be empty${NC}"
        return 1
    fi
    
    cd backend
    
    echo "Creating Heroku app..."
    heroku create $app_name 2>/dev/null || echo "App already exists"
    
    echo "Setting environment variables..."
    heroku config:set APP_ENV=production --app=$app_name
    heroku config:set FLASK_ENV=production --app=$app_name
    
    echo "Deploying..."
    git push heroku main
    
    cd ..
    
    echo -e "${GREEN}✓ Heroku deployment successful!${NC}"
    echo "Backend URL: https://$app_name.herokuapp.com"
    echo "View logs: heroku logs --tail --app=$app_name"
}

# Netlify Deployment
deploy_netlify() {
    echo -e "${YELLOW}Starting Netlify deployment...${NC}"
    
    if ! command -v netlify &> /dev/null; then
        echo -e "${RED}Netlify CLI is not installed.${NC}"
        echo "Install with: npm install -g netlify-cli"
        return 1
    fi
    
    cd frontend
    
    echo "Logging in to Netlify..."
    netlify login
    
    echo "Deploying..."
    netlify deploy --prod
    
    cd ..
    
    echo -e "${GREEN}✓ Netlify deployment successful!${NC}"
}

# AWS Deployment
deploy_aws() {
    echo -e "${YELLOW}AWS Deployment Guide${NC}"
    echo ""
    echo "For detailed AWS deployment instructions, see DEPLOYMENT.md"
    echo ""
    echo "Quick steps:"
    echo "1. Create EC2 instance (Ubuntu 22.04 LTS)"
    echo "2. Create S3 bucket for frontend"
    echo "3. Create RDS database (optional)"
    echo "4. Follow the AWS section in DEPLOYMENT.md"
}

# DigitalOcean Deployment
deploy_digitalocean() {
    echo -e "${YELLOW}DigitalOcean Deployment Guide${NC}"
    echo ""
    echo "For detailed DigitalOcean deployment instructions:"
    echo "1. Create a Droplet (Ubuntu 22.04)"
    echo "2. Use Docker Compose for easy deployment"
    echo "3. Use App Platform for managed deployment"
    echo ""
    echo "Quick Docker deployment:"
    echo "  scp -r . root@your-droplet-ip:/app"
    echo "  ssh root@your-droplet-ip"
    echo "  cd /app && docker-compose up -d"
}

# Main loop
while true; do
    show_menu
    
    case $choice in
        1)
            deploy_docker
            ;;
        2)
            deploy_heroku
            ;;
        3)
            deploy_netlify
            ;;
        4)
            deploy_aws
            ;;
        5)
            deploy_digitalocean
            ;;
        6)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice. Please try again.${NC}"
            ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
done
