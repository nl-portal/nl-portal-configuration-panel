#!/bin/sh
echo "Start replacing env vars"

cd /usr/share/nginx/html/
envsubst < config.template.js > config.js
cd -

echo "Done replacing env vars"

origin() {
  printf '%s' "$1" | sed -nE 's#^(https?://[^/]+).*#\1#p'
}

oidc_origin=$(origin "${OIDC_URL}")
api_origin=$(origin "${CONFIG_PANEL_REST_API_URL}")

mkdir -p /tmp/nginx
cat > /tmp/nginx/csp.conf <<EOF
set \$csp "default-src 'self'; img-src 'self' data:; script-src 'self' 'nonce-\$request_id'; style-src 'self' 'unsafe-inline'; connect-src 'self' ${oidc_origin} ${api_origin}; frame-src 'self' ${oidc_origin}; frame-ancestors 'none'";
EOF

echo "Content-Security-Policy written to /tmp/nginx/csp.conf"
