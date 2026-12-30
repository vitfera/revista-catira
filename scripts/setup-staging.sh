#!/bin/sh
set -eu

target_url="${CATIRA_STG_URL%/}"
source_url="$(cat /seed/source-url.txt)"

case "$target_url" in
	http://?*|https://?*) ;;
	*) printf 'Informe a URL completa do staging em CATIRA_STG_URL.\n' >&2; exit 1 ;;
esac

run_wp() {
	wp --skip-plugins --skip-themes "$@"
}

if ! run_wp core is-installed --url="$target_url"; then
	printf 'A cópia do banco está indisponível. Confira a inicialização do MariaDB no volume de staging.\n' >&2
	exit 1
fi

ready_url="$(run_wp option get catira_staging_ready_url 2>/dev/null || true)"
if [ "$ready_url" = "$target_url" ]; then
	printf 'O WordPress de staging já está configurado em %s.\n' "$target_url"
	exit 0
fi

if [ -n "$ready_url" ]; then
	printf 'O banco de staging já está configurado para %s.\n' "$ready_url" >&2
	exit 1
fi

home_url="$(run_wp option get home)"
if [ -z "$source_url" ] || { [ "$home_url" != "$source_url" ] && [ "$home_url" != "$target_url" ]; }; then
	printf 'O banco encontrado não corresponde à origem da cópia de staging.\n' >&2
	exit 1
fi

run_wp user get catira --field=ID >/dev/null
tar -xzf /seed/wp-content.tar.gz -C /var/www/html/wp-content
run_wp core update-db

# Replace URLs only after files are available so attachment links resolve on first use.
if [ "$source_url" != "$target_url" ]; then
	run_wp search-replace "$source_url" "$target_url" --all-tables-with-prefix \
		--skip-columns=guid --report-changed-only
fi

run_wp option update home "$target_url"
run_wp option update siteurl "$target_url"
run_wp option update blog_public 0

run_wp eval '
	foreach ( get_users( array( "fields" => "ID" ) ) as $user_id ) {
		wp_set_password( wp_generate_password( 32 ), $user_id );
		WP_Session_Tokens::get_instance( $user_id )->destroy_all();
		WP_Application_Passwords::delete_all_application_passwords( $user_id );
	}
'

run_wp user reset-password catira --skip-email --show-password
run_wp option update catira_staging_ready_url "$target_url"
