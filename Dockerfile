FROM php:8.3-apache

# ---- 系统依赖 + Moodle 5.3 必需的 PHP 扩展 ----
RUN apt-get update && apt-get install -y --no-install-recommends \
        curl git unzip ca-certificates \
        libpng-dev libjpeg62-turbo-dev libfreetype6-dev \
        libzip-dev libicu-dev libxml2-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" gd zip intl soap bcmath exif mysqli pdo_mysql opcache \
    && rm -rf /var/lib/apt/lists/*
# 说明：curl / mbstring / sodium 官方 PHP 镜像已内置，无需安装；
# ldap 仅 LDAP 认证需要，如需可自行加 libldap2-dev + docker-php-ext-configure ldap --with-libdir=lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)

# ---- PHP 配置（Moodle 环境检查要求）----
RUN { \
      echo 'max_input_vars = 5000'; \
      echo 'upload_max_filesize = 256M'; \
      echo 'post_max_size = 256M'; \
      echo 'memory_limit = 256M'; \
      echo 'max_execution_time = 300'; \
      echo 'date.timezone = Asia/Shanghai'; \
    } > /usr/local/etc/php/conf.d/moodle.ini

# ---- Apache：根目录指向 public/（Moodle 5.1+ 起的硬性要求）----
RUN a2enmod rewrite
COPY apache-moodle.conf /etc/apache2/sites-available/000-default.conf

# ---- Moodle 5.3.2 源码 ----
RUN curl -fsSL https://github.com/moodle/moodle/archive/refs/tags/v5.3.2.tar.gz -o /tmp/moodle.tar.gz \
    && mkdir -p /var/www/moodle \
    && tar -xzf /tmp/moodle.tar.gz -C /var/www/moodle --strip-components=1 \
    && rm /tmp/moodle.tar.gz \
    && chown -R www-data:www-data /var/www/moodle

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /var/www/moodle
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["apache2-foreground"]
