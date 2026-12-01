shader_type canvas_item;

// lowk copying from this and modifying it a bit:
// https://www.reddit.com/r/godot/comments/1xcms1i/a_10line_hit_flash_shader_for_godot_4_that_can/

uniform vec4 flash_color: source_color = vec4(1.0);
uniform float flash_amount: hint_range(0.0, 1.0) = 0.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash_amount);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
