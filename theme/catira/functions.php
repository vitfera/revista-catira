<?php
/**
 * Catira theme styles.
 */

add_action( 'after_setup_theme', static function () {
	add_editor_style( 'style.css' );
} );

add_action( 'wp_enqueue_scripts', static function () {
	$stylesheet = get_theme_file_path( 'style.css' );

	wp_enqueue_style(
		'catira',
		get_theme_file_uri( 'style.css' ),
		array(),
		(string) filemtime( $stylesheet )
	);
} );
