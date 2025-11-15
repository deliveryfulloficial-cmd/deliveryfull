#!/usr/bin/env bash
set -e

DOMAIN="deliveryfull.io"
EMAIL="contato@deliveryfull.io"
APP_DIR="/root/deliveryfull"
REPO_URL="https://github.com/deliveryfulloficial-cmd/deliveryfull.git"
DB_NAME="deliveryfull"
DB_USER="root"
DB_PASSWORD="Mai042324Mai"
PMA_USER="admin"
PMA_PASS="$(openssl rand -hex 12)"

echo "Atualizando pacotes..."
sudo apt update -y && sudo apt upgrade -y
echo "Pacotes atualizados"

echo "Instalando ferramentas base..."
sudo apt install -y git curl ufw
echo "Ferramentas instaladas"

echo "Instalando Nginx, Certbot e MySQL..."
sudo apt install -y nginx certbot python3-certbot-nginx mysql-server
echo "nginx instalado e configurado (base)"
echo "mysql Instalado"

echo "Instalando PHP-FPM e extensões necessárias..."
sudo add-apt-repository -y universe || true
sudo apt install -y php-fpm php-mysql php-json php-curl php-zip php-gd php-xml php-mbstring apache2-utils
echo "PHP-FPM instalado"

echo "Instalando phpMyAdmin..."
sudo DEBIAN_FRONTEND=noninteractive apt install -y phpmyadmin || true
echo "phpMyAdmin Instalado"

echo "Instalando Node.js 20 (NodeSource) e PM2..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
sudo npm i -g pm2 serve
echo "Node.js + PM2 instalados"

if [ ! -d "$APP_DIR" ]; then
  echo "Clonando projeto..."
  sudo git clone "$REPO_URL" "$APP_DIR"
else
  echo "Atualizando projeto..."
  cd "$APP_DIR" && sudo git pull
fi
echo "Projeto disponível em $APP_DIR"

cd "$APP_DIR"
echo "Instalando dependências do projeto..."
sudo npm install
echo "Dependências instaladas"

echo "Criando backend/.env.production..."
sudo tee backend/.env.production > /dev/null <<EOF
NODE_ENV=production
PORT=3001
DB_HOST=127.0.0.1
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
JWT_SECRET=$(openssl rand -hex 32)
FRONT_SITE_BASE_URL=https://$DOMAIN
AUTH_OTP=on
TZ=America/Sao_Paulo
SAAS_CHECK_ENABLED=true
SAAS_CHECK_SCHEDULE_CRON=0 9 * * *
SAAS_CHECK_TIMEZONE=America/Sao_Paulo
SAAS_DIAS_SUSPENSAO=6
SAAS_DIAS_INATIVACAO=10
SAAS_CHECK_RUN_ON_BOOT=false
EOF
echo "backend/.env.production criado"

echo "Criando .env.production (frontend)..."
sudo tee .env.production > /dev/null <<EOF
VITE_API_BASE_URL=https://$DOMAIN/api
EOF
echo ".env.production criado"

echo "Preparando banco de dados..."
sudo mysql -e "CREATE DATABASE IF NOT EXISTS $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';"
sudo mysql -e "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost'; FLUSH PRIVILEGES;"
sudo mysql "$DB_NAME" -u "$DB_USER" -p"$DB_PASSWORD" < database_setup.sql
echo "Banco criado e schema importado"

echo "Configurando proxy reverso Nginx..."
sudo tee /etc/nginx/sites-available/$DOMAIN > /dev/null <<'EOF'
server {
  listen 80;
  server_name DOMAIN_PLACEHOLDER www.DOMAIN_PLACEHOLDER;

  location / {
    proxy_pass http://127.0.0.1:4173/;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }

  location /api/ {
    proxy_pass http://127.0.0.1:3001/api/;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }

  location /socket.io/ {
    proxy_pass http://127.0.0.1:3001/socket.io/;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }

  location /phpmyadmin {
    alias /usr/share/phpmyadmin;
    index index.php;
    auth_basic "Restricted";
    auth_basic_user_file /etc/nginx/.pma_pass;

    location ~ \.php$ {
      include snippets/fastcgi-php.conf;
      fastcgi_pass unix:FASTCGI_SOCK_PLACEHOLDER;
      fastcgi_param SCRIPT_FILENAME $request_filename;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|html|svg)$ {
      try_files $uri =404;
    }
  }
}
EOF
PHP_FPM_SOCK=$(ls /run/php/php*-fpm.sock | head -n1)
sudo sed -i "s/DOMAIN_PLACEHOLDER/$DOMAIN/g" /etc/nginx/sites-available/$DOMAIN
sudo sed -i "s#FASTCGI_SOCK_PLACEHOLDER#$PHP_FPM_SOCK#g" /etc/nginx/sites-available/$DOMAIN
sudo ln -sf /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/$DOMAIN
sudo nginx -t
sudo systemctl reload nginx
echo "proxy reverso criado"

echo "Protegendo phpMyAdmin com Basic Auth..."
sudo htpasswd -bc /etc/nginx/.pma_pass "$PMA_USER" "$PMA_PASS"
sudo systemctl reload nginx
echo "phpMyAdmin protegido"

echo "Configurando firewall..."
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
yes | sudo ufw enable
echo "Firewall configurado"

echo "Gerando certificados SSL..."
sudo certbot --nginx -d $DOMAIN -d www.$DOMAIN -m $EMAIL --agree-tos --redirect --non-interactive
echo "Certificado Criado"

echo "Build e start com PM2..."
sudo npm run pm2:prod
echo "Aplicação construída e PM2 iniciado"

echo "Configurando PM2 para iniciar no boot..."
sudo pm2 startup systemd -u root --hp /root
sudo pm2 save
echo "PM2 configurado para inicialização automática"

echo "Verificando serviços..."
sudo pm2 list
sudo bash -c "curl -s -o /dev/null -w 'HTTP Frontend: %{http_code}\n' https://$DOMAIN"
sudo bash -c "curl -s -o /dev/null -w 'HTTP API: %{http_code}\n' https://$DOMAIN/api"

echo "Concluído: nginx instalado e configurado, proxy reverso ativo, certificados SSL gerados, MySQL pronto, Node/PM2 ativos e app publicada em https://$DOMAIN"
echo "phpMyAdmin disponível em https://$DOMAIN/phpmyadmin"
echo "Credenciais phpMyAdmin: $PMA_USER / $PMA_PASS"