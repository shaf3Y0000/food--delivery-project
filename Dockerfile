FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
COPY export.json /usr/share/nginx/html/export.json
EXPOSE 80
