#!/bin/sh
set -e

# Substitute environment variables in nginx config
envsubst '${BACKEND_URL} ${PORT}' < /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf

# If PORT is set (Railway), update nginx to listen on that port
if [ -n "$PORT" ]; then
    sed -i "s/listen 80/listen $PORT/g" /etc/nginx/conf.d/default.conf
fi

exec "$@"
