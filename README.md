# Nexus Repository Setup with Docker and SSL

This setup provides a complete Nexus Repository installation using Docker, with **Traefik** as a containerized reverse proxy and automatic SSL certificates.

## Prerequisites

- Docker and Docker Compose installed
- Domain `nexus.example.com` pointing to this server's IP address (replace `example.com` with your domain)
- Ports 80 and 443 open in firewall

## Configuration

Before running the setup, you need to customize the following:

1. **Update domain names in `docker-compose.yml`:**
   - Replace `example.com` with your actual domain in all Traefik router rules
   - Update `traefik.http.routers.traefik.rule=Host(\`traefik.example.com\`)` 
   - Update `traefik.http.routers.nexus.rule=Host(\`nexus.example.com\`)`
   - Update `X-Forwarded-Host=nexus.example.com`

2. **Update email in `traefik.yml`:**
   - Change `admin@example.com` to your email address for Let's Encrypt certificates

3. **Generate Traefik dashboard password (optional):**
   - Generate a password hash: `echo $(htpasswd -nb admin YOUR_PASSWORD) | sed -e s/\\$/\\$\\$/g`
   - Update the hash in `docker-compose.yml` at `traefik.http.middlewares.auth.basicauth.users`

## Quick Start

1. **Edit configuration:**
   ```bash
   # Edit traefik.yml and change the email address and domain
   nano traefik.yml
   ```

2. **Run setup script:**
   ```bash
   chmod +x setup-traefik.sh
   ./setup-traefik.sh
   ```
   
   The script will:
   - Create acme.json for SSL certificates
   - Prompt for your email and Traefik dashboard password
   - Start all services

3. **Wait for Nexus to initialize:**
   ```bash
   # Check logs to see when Nexus is ready (may take 2-3 minutes)
   docker-compose logs -f nexus
   ```
   
   Look for: `Started Sonatype Nexus OSS 3.x.x`

4. **Get initial admin password:**
   ```bash
   docker exec nexus cat /nexus-data/admin.password
   ```

5. **Access Nexus:**
   - Open browser: `https://nexus.example.com` (replace `example.com` with your domain)
   - Login with username: `admin`
   - Use the password from step 4
   - You'll be prompted to change the password and configure anonymous access

6. **Traefik Dashboard (optional):**
   - Access at: `https://traefik.example.com` (replace `example.com` with your domain)
   - Login with username: `admin` and the password you set during setup

## Manual Setup

If you prefer to set up manually:

1. **Create acme.json:**
   ```bash
   touch acme.json
   chmod 600 acme.json
   ```

2. **Edit traefik.yml:**
   - Change the email address for Let's Encrypt

3. **Generate Traefik dashboard password:**
   ```bash
   echo $(htpasswd -nb admin YOUR_PASSWORD) | sed -e s/\\$/\\$\\$/g
   ```
   Update the password hash in `docker-compose.yml` (line with `traefik.http.middlewares.auth.basicauth.users`)

4. **Start services:**
   ```bash
   docker-compose up -d
   ```

## Configuration Files

- `docker-compose.yml` - Docker Compose file with Nexus and Traefik
- `traefik.yml` - Traefik configuration with Let's Encrypt SSL
- `setup-traefik.sh` - Automated Traefik setup script

## Important Notes

- **Data Persistence**: Nexus data is stored in a Docker volume named `nexus-data`. To backup:
  ```bash
  docker run --rm -v nexus_nexus-data:/data -v $(pwd):/backup ubuntu tar czf /backup/nexus-backup.tar.gz /data
  ```

- **Memory Settings**: Default JVM settings are configured for 2.7GB heap. Adjust in `docker-compose.yml` if needed.

- **Firewall**: Ensure ports 80 and 443 are open:
  ```bash
  sudo ufw allow 80/tcp
  sudo ufw allow 443/tcp
  ```

- **SSL Certificate Renewal**: Traefik automatically renews certificates via Let's Encrypt. No manual intervention needed.

- **Traefik Benefits**: 
  - Automatic service discovery via Docker labels
  - Automatic SSL certificate management
  - Better Docker integration
  - Easy to add more services later

## Troubleshooting

- **Nexus not accessible**: Check if containers are running:
  ```bash
  docker-compose ps
  docker-compose logs nexus
  ```

- **SSL errors**: Verify DNS is pointing correctly:
  ```bash
  dig nexus.example.com
  ```

- **Traefik errors**: Check Traefik logs:
  ```bash
  docker-compose logs traefik
  ```

- **Certificate issues**: Check acme.json:
  ```bash
  cat acme.json
  ```

- **Dashboard not accessible**: Make sure you've set up the Traefik dashboard password in `docker-compose.yml` and that `traefik.example.com` DNS is pointing to your server.

## Stopping and Removing

To stop all services:
```bash
docker-compose down
```

To remove all services and data (WARNING: This deletes all repositories and data):
```bash
docker-compose down -v
```
