shader_type canvas_item;

// fog of war for the minimap
// fog_mask is white where the player has explored and black where they haven't

uniform sampler2D fog_mask: filter_linear;
uniform vec4 fog_color: source_color = vec4(0.01, 0.02, 0.05, 0.92);

void fragment() {
	float opacity = COLOR.a; // store the opacity of the color
	vec4 map_color = texture(TEXTURE, UV);
	float explored = texture(fog_mask, UV).r;
	COLOR = mix(fog_color, map_color, explored);
	COLOR.a *= opacity; // restore the opacity back
}
