shader_type canvas_item;

// The fabric behind this layer never moves. Only these figures drift, diagonally,
// forever (TIME wraps naturally, so there is no restart or seam).
uniform sampler2D figure_texture : repeat_enable, filter_linear_mipmap;
uniform float tile_period = 207.0;
uniform float scroll_speed = 18.0;
uniform vec2 scroll_direction = vec2(1.0, -1.0);
uniform vec2 canvas_size = vec2(1152.0, 648.0);

void fragment() {
	vec2 direction = normalize(scroll_direction);
	// Subtract the travel direction because sampling further along the texture
	// moves the visible figures the opposite way.
	vec2 pixels = UV * canvas_size - direction * scroll_speed * TIME;
	COLOR = texture(figure_texture, pixels / tile_period);
}
