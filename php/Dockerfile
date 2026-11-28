FROM php:8.3-fpm

# 回答求められたらデフォルト
ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt -y install wget curl default-mysql-client vim lsof sudo tree cron git unzip less procps \
    && rm -rf /var/lib/apt/lists/*

# mysql / mysqldump（MariaDB クライアント）が MySQL 8.4 の自己署名証明書で接続エラーになるので検証しない
# wp db export / import もこれを使う
RUN printf '[client]\nssl-verify-server-cert=off\n' > /etc/mysql/mariadb.conf.d/99-local.cnf

# php package（WordPress の推奨拡張）
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions mysqli pdo_mysql gd imagick exif zip intl bcmath opcache apcu

# php.ini
RUN cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini" \
    && { \
        echo 'date.timezone = Asia/Tokyo'; \
        echo 'upload_max_filesize = 100M'; \
        echo 'post_max_size = 100M'; \
        echo 'memory_limit = 512M'; \
        echo 'max_execution_time = 300'; \
        echo 'max_input_vars = 5000'; \
        echo 'error_log = /var/log/php_errors.log'; \
    } > "$PHP_INI_DIR/conf.d/zz-custom.ini" \
    && touch /var/log/php_errors.log && chmod 777 /var/log/php_errors.log

# composer
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# WP-CLI（root で使うときは --allow-root。sudo -u www-data wp ... でも可）
RUN curl -sSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

# 日本時間
ENV TZ=Asia/Tokyo
# 言語設定 UTF-8を使えるようにする
ENV LC_ALL=C.UTF-8

# 起動スクリプト（crontab 反映 → cron 起動 → php-fpm 実行）
# crontab は compose.yaml で php/volumes を /docker/volumes にマウントして渡す
COPY cmd.sh /cmd.sh
CMD ["sh" , "/cmd.sh"]
