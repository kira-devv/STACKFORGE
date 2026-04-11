FROM debian:bullseye

RUN apt-get update && apt-get install -y \
    php7.4-fpm php7.4-mysql php7.4-curl php7.4-gd \
    php7.4-mbstring php7.4-xml php7.4-zip \
    wget curl mariadb-client && rm -rf /var/lib/apt/lists/*

RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

RUN mkdir -p /var/www/html && \
    wp core download --allow-root --path=/var/www/html

COPY conf/setup.sh /setup.sh
RUN chmod +x /setup.sh

EXPOSE 9000
ENTRYPOINT ["/setup.sh"]
