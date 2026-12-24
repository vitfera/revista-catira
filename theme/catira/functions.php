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

add_filter( 'render_block_core/post-excerpt', static function ( $content, $block, $instance ) {
	$classes = explode( ' ', $block['attrs']['className'] ?? '' );

	if ( in_array( 'catira-article-deck', $classes, true ) && ! has_excerpt( $instance->context['postId'] ?? 0 ) ) {
		return '';
	}

	return $content;
}, 10, 3 );
