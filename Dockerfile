FROM php:8.1-apache AS build

ARG DOLIBARR_VERSION=19.0.4
ENV DOLIBARR_HOME=/var/www/html

RUN apt-get update && apt-get install -y unzip curl libicu-dev libxml2-dev libonig-dev mariadb-client \
    && docker-php-ext-install intl mysqli pdo pdo_mysql xml mbstring \
    && a2enmod rewrite headers \
    && rm -rf /var/lib/apt/lists/*

RUN curl -L -o /tmp/dolibarr.zip https://github.com/Dolibarr/dolibarr/archive/refs/tags/${DOLIBARR_VERSION}.zip \
    && unzip /tmp/dolibarr.zip -d /tmp \
    && mv /tmp/dolibarr-${DOLIBARR_VERSION}/htdocs/* ${DOLIBARR_HOME}/ \
    && rm -rf /tmp/dolibarr.zip /tmp/dolibarr-${DOLIBARR_VERSION}

COPY dolibarr.conf /etc/apache2/sites-available/000-default.conf

RUN mkdir -p ${DOLIBARR_HOME}/documents \
    && chown -R www-data:www-data ${DOLIBARR_HOME} \
    && chmod -R 755 ${DOLIBARR_HOME}

EXPOSE 80

CMD ["apache2-foreground"]
