#!/data/data/com.termux/files/usr/bin/bash
# ═══════════════════════════════════════════════════════════════
#  MARGA 809 — Termux Deploy Script
#  Jalankan di Termux:
#    bash setup-termux.sh          -> nyalakan website (lokal + tunnel cepat)
#    bash setup-termux.sh domain   -> setup domain 809.chiperx.cyou (sekali saja)
# ═══════════════════════════════════════════════════════════════
set -e

REPO="https://github.com/valngawi-droid/809-id.git"
BRANCH="arena/01a04230-809-id"
WEBROOT="$HOME/809-web"
PORT=8080
DOMAIN="809.chiperx.cyou"
TUNNEL_NAME="809"

echo "⛧ [1/4] Install paket (git, python, cloudflared)..."
pkg update -y >/dev/null 2>&1 || true
pkg install -y git python cloudflared termux-api >/dev/null 2>&1 || pkg install -y git python cloudflared >/dev/null 2>&1

echo "⛧ [2/4] Ambil / update website dari GitHub..."
if [ -d "$WEBROOT/.git" ]; then
  git -C "$WEBROOT" fetch origin "$BRANCH"
  git -C "$WEBROOT" reset --hard "origin/$BRANCH"
else
  rm -rf "$WEBROOT"
  git clone --depth 1 --branch "$BRANCH" "$REPO" "$WEBROOT"
fi

echo "⛧ [3/4] Nyalakan web server di port $PORT..."
# matikan server lama jika ada
pkill -f "http.server $PORT" 2>/dev/null || true
sleep 1
termux-wake-lock 2>/dev/null || true
nohup python -m http.server "$PORT" --directory "$WEBROOT" --bind 127.0.0.1 \
  > "$HOME/809-server.log" 2>&1 &
sleep 2
echo "   ✔ Website lokal: http://localhost:$PORT"

# ── MODE DOMAIN (sekali setup) ─────────────────────────────────
if [ "${1:-}" = "domain" ]; then
  echo "⛧ [4/4] Setup Cloudflare Tunnel untuk $DOMAIN ..."
  echo ""
  echo "   Ikuti langkahnya:"
  echo "   1. Browser akan terbuka -> login Cloudflare -> pilih domain chiperx.cyou"
  cloudflared tunnel login
  cloudflared tunnel create "$TUNNEL_NAME" 2>/dev/null || echo "   (tunnel '$TUNNEL_NAME' sudah ada, lanjut...)"
  cloudflared tunnel route dns --overwrite-dns "$TUNNEL_NAME" "$DOMAIN"
  mkdir -p "$HOME/.cloudflared"
  CREDFILE=$(ls "$HOME/.cloudflared"/*.json 2>/dev/null | head -1)
  cat > "$HOME/.cloudflared/config.yml" <<EOF
tunnel: $TUNNEL_NAME
credentials-file: $CREDFILE
ingress:
  - hostname: $DOMAIN
    service: http://localhost:$PORT
  - service: http_status:404
EOF
  echo ""
  echo "═══════════════════════════════════════════════"
  echo "  Setup selesai! Menyalakan tunnel..."
  echo "  Website LIVE di: https://$DOMAIN"
  echo "  (biarkan Termux tetap terbuka)"
  echo "═══════════════════════════════════════════════"
  cloudflared tunnel run "$TUNNEL_NAME"

# ── MODE CEPAT (tanpa login, URL acak) ─────────────────────────
else
  echo "⛧ [4/4] Nyalakan tunnel cepat (URL acak trycloudflare)..."
  echo ""
  echo "   ➜ Untuk pakai domain $DOMAIN, jalankan: bash setup-termux.sh domain"
  echo "   ➜ URL publik akan muncul di bawah (https://xxxx.trycloudflare.com)"
  echo "   ➜ Biarkan Termux tetap terbuka. Ctrl+C untuk berhenti."
  echo ""
  cloudflared tunnel --url "http://localhost:$PORT"
fi
