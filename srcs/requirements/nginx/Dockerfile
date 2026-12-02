FROM debian:bookworm

ARG	CERT_FOLDER CERTIFICATE KEY COUNTRY STATE LOCALITY ORGANIZATION UNIT COMMON_NAME

RUN apt-get update && \
    apt-get install -y --no-install-recommends nginx openssl gettext-base && \
    rm -rf /var/lib/apt/lists/*


RUN mkdir -p ${CERT_FOLDER} && \
    openssl req -newkey rsa:4096 -x509 -sha256 -days 365 -nodes \
    -out ${CERTIFICATE} \
    -keyout ${KEY} \
    -subj "/C=${COUNTRY}/ST=${STATE}/L=${LOCALITY}/O=${ORGANIZATION}/OU=${UNIT}/CN=${COMMON_NAME}"

COPY conf/nginx.conf /etc/nginx/
COPY conf/server.conf.template /etc/nginx/server.conf.template

RUN mkdir -p /var/www/
RUN chown -R www-data:www-data /var/www/

EXPOSE 443

CMD ["sh", "-c", "envsubst '${COMMON_NAME} ${CERTIFICATE} ${KEY}' < /etc/nginx/server.conf.template > /etc/nginx/conf.d/server.conf && exec nginx -g 'daemon off;'"]