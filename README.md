# WordPress ローカル調査環境（nginx + php-fpm 8.3 + MySQL 8.4 + phpMyAdmin）

SSL なし（http のみ）のローカル用。

## 起動
```
$ cp .env.sample .env   # 必要ならポート・DB 名などを編集
$ docker compose up -d --build
```
- サイト: http://localhost:2508/ （ポートは .env の WEB_HOST_PORT）
- 管理画面: http://localhost:2508/wp/manage （SiteGuard でログイン URL を変更しているため。wp-login.php は 404）
- phpMyAdmin: http://localhost:2580/ （root / .env の MYSQL_ROOT_PASSWORD）

## サイトの配置
```
# 1. src/ に WordPress 一式（wp-load.php などがある階層）を置く
# 2. wp-config.php の DB 接続を合わせる
define( 'DB_NAME', 'wordpress' );     // .env の MYSQL_DATABASE
define( 'DB_USER', 'wordpress' );     // .env の MYSQL_USER
define( 'DB_PASSWORD', 'wordpress' ); // .env の MYSQL_PASSWORD
define( 'DB_HOST', 'mysql' );
# $table_prefix は本番と同じにする

# 調査用にあると便利な設定
define( 'WP_DEBUG', true );
define( 'WP_DEBUG_LOG', true );       // wp-content/debug.log に記録
define( 'WP_DEBUG_DISPLAY', false );
define( 'FS_METHOD', 'direct' );      // プラグイン追加で FTP 情報を聞かれないように
```

## 巡縁（jyun-en.jp）のローカル構成
- 本番と同じく WordPress 本体は `src/wp/`、サイトのトップ（home）は `src/index.php` から `wp/` を読み込む
- `src/wp/wp-config.php` の DB 接続をローカル用に変更済み（本番の値は `wp-config.php.orig`）
- 本番 DB のコピーなので、お客様にメールが送られないよう次の対策をしている
  - `DISABLE_WP_CRON`（WooCommerce のメール・リマインダー等の予約処理を動かさない）
  - `wp-content/mu-plugins/zz-local-block-mail.php` で wp_mail をすべて止め、宛先・件名を debug.log に記録
  - ※ どちらも本番には持っていかないこと
- テーマ内に `https://jyun-en.jp/...` が直書きされている箇所（header.php の CSS など）は本番を参照する

### DB を入れ直す
```
# 1. ダンプを取り込む（先頭の MariaDB 専用の 1 行を飛ばす。362MB で約 2 分）
tail -n +2 src/wp/jyun-en_.sql | docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" wordpress'

# 2. 本番 URL をローカル URL に置き換える（約 10 分。コンテナ内で動かすので接続が切れても止まらない）
docker compose exec -d php sh -c 'sh /docker/volumes/search-replace.sh http://localhost:2508 > /tmp/search-replace.log 2>&1'
docker compose exec php tail -f /tmp/search-replace.log   # 「DONE」が出たら完了
```

## よく使うコマンド（docker compose exec php bash の中で）
```
cd wp   # WordPress 本体は src/wp
wp core version --allow-root
wp plugin list --allow-root
wp user create admin admin@example.com --role=administrator --user_pass=password --allow-root
wp user update 1 --user_pass=password --allow-root   # 管理者のパスワードを再設定
wp db export /var/www/html/backup.sql --allow-root

tail -f wp-content/debug.log       # WP_DEBUG_LOG の出力
tail -f /var/log/php_errors.log    # PHP のエラーログ
```

## 作り直す
```
docker compose down -v   # DB（mysql-data ボリューム）も消える
```
