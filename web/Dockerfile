# web/Dockerfile — static front end served by nginx, proxying /api to API_HOST.
FROM nginx:1.27-alpine

ENV API_HOST=api \
    NGINX_ENTRYPOINT_LOCAL_RESOLVERS=1

COPY default.conf.template /etc/nginx/templates/default.conf.template
COPY site/ /usr/share/nginx/html/

EXPOSE 80
