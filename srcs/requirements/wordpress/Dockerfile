FROM debian:bookworm

ARG	PHPPATH=/etc/php/8.2/fpm
RUN apt-get update && apt-get install -y --no-install-recommends \
    php8.2-fpm php8.2-mysql php8.2-curl php8.2-mbstring php8.2-xml php8.2-zip \
    mariadb-client wget ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN	wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
	chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

RUN mkdir -p /run/php/ && \
    mkdir -p /var/run/php && \
    mkdir -p /var/www/inception/

RUN chown -R www-data:www-data /var/www/inception

RUN sed -i 's|^listen = .*|listen = 1920|' /etc/php/8.2/fpm/pool.d/www.conf
RUN sed -i 's|^;*clear_env = .*|clear_env = no|' /etc/php/8.2/fpm/pool.d/www.conf

COPY conf/wp-config.php /tmp/wp-config.php
COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

EXPOSE 1920

ENTRYPOINT [ "setup.sh" ]
CMD	["php-fpm8.2", "--nodaemonize"]
