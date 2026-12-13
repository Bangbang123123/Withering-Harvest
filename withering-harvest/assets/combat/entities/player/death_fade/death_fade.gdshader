shader_type canvas_item;

uniform vec2 center = vec2(0.5, 0.5);
uniform float radius = 2.5;
uniform float softness : hint_range(0.0, 0.5) = 0.08;
uniform vec4 fade_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 offset = (UV - center) * vec2(aspect, 1.0);
	float dist = length(offset);

	float alpha = smoothstep(radius - softness, radius, dist);
	COLOR = vec4(fade_color.rgb, alpha * fade_color.a);
}
