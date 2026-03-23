shader_type canvas_item;

uniform float scale = 0.2;
uniform sampler2D overlay_tex: repeat_enable, filter_linear;
varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
	vec4 overlay_color = texture(overlay_tex, world_position * scale);
	COLOR = mix(COLOR * COLOR, overlay_color, 0.2);
}
