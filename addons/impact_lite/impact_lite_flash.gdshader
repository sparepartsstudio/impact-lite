shader_type canvas_item;
// Used by ImpactLite.flash(): mixes the sprite toward a color while keeping its shape (alpha).

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR already holds the texture color times modulate here
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash);
}
