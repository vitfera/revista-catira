#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."
destination="${1:-staging-data}"

if [[ -e "$destination" || -L "$destination" ]]; then
	printf 'O diretório %s já existe. Informe outro nome para a cópia.\n' "$destination" >&2
	exit 1
fi

parent="$(dirname "$destination")"
mkdir -p "$parent"
temporary="$(mktemp -d "$parent/.catira-export.XXXXXXXX")"
trap 'rm -rf -- "$temporary"' EXIT

docker compose run --rm --no-deps --entrypoint wp setup \
	option get home > "$temporary/source-url.txt"

docker compose exec -T db sh -ec '
	export MYSQL_PWD="$MARIADB_PASSWORD"
	exec mariadb-dump --single-transaction --quick --no-tablespaces \
		--user="$MARIADB_USER" "$MARIADB_DATABASE"
' | gzip -n > "$temporary/database.sql.gz"

docker compose exec -T wordpress tar -C /var/www/html/wp-content \
	-czf - uploads languages > "$temporary/wp-content.tar.gz"

gzip -t "$temporary/database.sql.gz" "$temporary/wp-content.tar.gz"
chmod 644 "$temporary"/{database.sql.gz,wp-content.tar.gz,source-url.txt}
mv "$temporary" "$destination"
printf 'Cópia de staging disponível em %s.\n' "$destination"
