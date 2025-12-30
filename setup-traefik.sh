#!/bin/bash

# Setup script for Traefik with Nexus Repository

set -e

echo "Setting up Traefik with Nexus Repository..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "Error: Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create acme.json if it doesn't exist
if [ ! -f acme.json ]; then
    touch acme.json
    chmod 600 acme.json
    echo "Created acme.json for SSL certificates"
fi

# Update email in traefik.yml
read -p "Enter your email for Let's Encrypt certificates (default: admin@example.com): " email
email=${email:-admin@example.com}
sed -i "s|email:.*|email: ${email}|" traefik.yml

# Generate Traefik dashboard password
echo ""
echo "Generating Traefik dashboard password..."
read -sp "Enter password for Traefik dashboard (user: admin): " password
echo ""

if command -v htpasswd &> /dev/null; then
    hashed=$(echo -n "$password" | htpasswd -nBi admin | cut -d: -f2)
else
    echo "htpasswd not found. Installing apache2-utils..."
    sudo apt-get update
    sudo apt-get install -y apache2-utils
    hashed=$(echo -n "$password" | htpasswd -nBi admin | cut -d: -f2)
fi

# Update docker-compose.yml with the hashed password
# Escape $ in hash to $$ for docker-compose.yml ($$ in yml = $ in value)
escaped_hash=$(echo "$hashed" | sed 's/\$/\$\$/g')
# Use sed for replacement, matching the full line with quotes
sed -i "s|\"traefik\.http\.middlewares\.auth\.basicauth\.users=admin:.*|\"traefik.http.middlewares.auth.basicauth.users=admin:${escaped_hash}\"  # Change this password|" docker-compose.yml

echo ""
echo "Starting services..."
docker compose up -d

echo ""
echo "Waiting for Nexus to initialize (this may take 2-3 minutes)..."
echo "You can check the logs with: docker-compose logs -f nexus"

sleep 10

echo ""
echo "Setup complete!"
echo ""
echo "Nexus Repository: https://nexus.example.com (replace example.com with your domain)"
echo "Traefik Dashboard: https://traefik.example.com (replace example.com with your domain, user: admin)"
echo ""
echo "To get the initial Nexus admin password, run:"
echo "  docker exec nexus cat /nexus-data/admin.password"
echo ""
echo "IMPORTANT: Update the domain names in docker-compose.yml (replace example.com with your actual domain)"
echo "Make sure your DNS is pointing your domains to this server's IP address."

