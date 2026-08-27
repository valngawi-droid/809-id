#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  MARGA 809 — Auto Deploy Script
#  Domain : 809.chiperx.cyou
#  Jalankan di VPS sebagai root (atau dengan sudo):
#    bash setup-vps.sh
# ═══════════════════════════════════════════════════════════════
set -euo pipefail

DOMAIN="809.chiperx.cyou"
REPO="https://github.com/valngawi-droid/809-id.git"
BRANCH="arena/01a04230-809-id"
WEBROOT="/var/www/809"

echo "⛧ [1/5] Install nginx, git, certbot..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx git certbot python3-certbot-nginx

echo "⛧ [2/5] Ambil website dari GitHub..."
if [ -d "$WEBROOT/.git" ]; then
  git -C "$WEBROOT" fetch origin "$BRANCH"
  git -C "$WEBROOT" reset --hard "origin/$BRANCH"
else
  rm -rf "$WEBROOT"
  git clone --depth 1 --branch "$BRANCH" "$REPO" "$WEBROOT"
fi
chown -R www-data:www-data "$WEBROOT"

echo "⛧ [3/5] Konfigurasi nginx untuk $DOMAIN..."
cat > /etc/nginx/sites-available/809 <<NGINX
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;

    root $WEBROOT;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }

    # cache aset statis
    location ~* \.(jpg|jpeg|png|gif|ico|css|js|woff2?)\$ {
        expires 7d;
        add_header Cache-Control "public";
    }

    gzip on;
    gzip_types text/css application/javascript text/html image/svg+xml;
}
NGINX

ln -sf /etc/nginx/sites-available/809 /etc/nginx/sites-enabled/809
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable --now nginx
systemctl reload nginx

echo "⛧ [4/5] Pasang SSL (HTTPS) via Let's Encrypt..."
certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos \
  --register-unsafely-without-email --redirect || {
  echo "⚠  SSL gagal (mungkin DNS belum full propagate). Website tetap jalan di HTTP."
  echo "   Coba lagi nanti dengan: certbot --nginx -d $DOMAIN --redirect"
}

echo "⛧ [5/5] Selesai!"
echo "═══════════════════════════════════════════════"
echo "  Website Marga 809 LIVE di:"
echo "  → https://$DOMAIN"
echo "═══════════════════════════════════════════════"
echo "  Untuk update di kemudian hari, jalankan lagi script ini,"
echo "  atau: git -C $WEBROOT pull"
