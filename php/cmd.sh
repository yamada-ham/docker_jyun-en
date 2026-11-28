#!/bin/sh
set -e

# crontab を反映（/etc/cron.d は root 所有・0644 でないと読まれないためコピーして権限を設定）
if [ -f /docker/volumes/crontab ]; then
    cp /docker/volumes/crontab /etc/cron.d/app
    chown root:root /etc/cron.d/app
    chmod 0644 /etc/cron.d/app
fi

# cron をバックグラウンドで起動して php-fpm をフォアグラウンドで実行
cron
exec php-fpm
