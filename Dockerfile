FROM nginx:1.25-alpine

# Config do Nginx (serve o HTML na porta 80, gzip + SPA fallback)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Aplicação
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
