#!/bin/sh
# 本番 URL をローカル URL に置き換える（php コンテナ内で実行）
# 使い方: sh /docker/volumes/search-replace.sh http://localhost:2508
TO=${1:-http://localhost}
TO_HOST=${TO#http://}
WP="wp --allow-root --path=/var/www/html/wp --skip-plugins --skip-themes"
for pair in "https://jyun-en.jp|$TO" "http://jyun-en.jp|$TO" "https:\\/\\/jyun-en.jp|http:\\/\\/$TO_HOST" "//jyun-en.jp|//$TO_HOST"; do
    from="${pair%%|*}"; to="${pair#*|}"
    echo "== $(date +%T) $from -> $to"
    $WP search-replace "$from" "$to" --all-tables-with-prefix --report-changed-only
done
$WP cache flush
echo "== $(date +%T) DONE"
