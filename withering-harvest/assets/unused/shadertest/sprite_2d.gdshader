shader_type canvas_item;

instance uniform float speed_h:hint_range(0.0,10.0,1.0);
instance uniform float speed_v:hint_range(0.0,10.0,1.0);
instance uniform float shadows:hint_range(0.0,10.0,1.0);
instance uniform float shadow_dissolve:hint_range(0.0,1.0,0.1);
instance uniform float shadow_distance_h:hint_range(0.0,1.0,0.01);
instance uniform float shadow_distance_v:hint_range(0.0,1.0,0.01);

instance uniform float h_frames;
instance uniform float v_frames;
instance uniform float current_frame;

void fragment() {
	vec2 frame_size = vec2(1.0/h_frames,1.0/v_frames);
	vec2 frame_pos = vec2(mod(current_frame,h_frames),floor(current_frame/h_frames)) * frame_size;
	
	// Adding shadows
	vec4 color;
	vec4 shadow;
	float vibration = abs(sin(TIME * speed_h) * shadow_distance_h);
	float fluctuation;
	for (float i = shadows; i >= 0.0; i--){
		fluctuation = cos(TIME * speed_v + i) * shadow_distance_v;
		shadow = texture(TEXTURE,UV + vec2(i * vibration,i * fluctuation));
		shadow.rgb = vec3(1.0) * (shadow_dissolve - i * vibration);
		
		vec2 lower_bound = step(frame_pos, UV + vec2(i * vibration,i * fluctuation));
		vec2 upper_bound = vec2(1.0) - step(frame_pos + frame_size, UV + vec2(i * vibration,i * fluctuation));
		float inside_mask = lower_bound.x * lower_bound.y * upper_bound.x * upper_bound.y;
		shadow.a *= inside_mask;
		
		color = color * (1.0 - shadow.a) + shadow * shadow.a;
	}
	for (float i = -shadows; i <= 0.0; i++){
		fluctuation = cos(TIME * speed_v + i) * shadow_distance_v;
		shadow = texture(TEXTURE,UV + vec2(i * vibration,i * fluctuation));
		shadow.rgb = vec3(1.0) * (shadow_dissolve - i * vibration);
		
		vec2 lower_bound = step(frame_pos, UV + vec2(i * vibration,i * fluctuation));
		vec2 upper_bound = vec2(1.0) - step(frame_pos + frame_size, UV + vec2(i * vibration,i * fluctuation));
		float inside_mask = lower_bound.x * lower_bound.y * upper_bound.x * upper_bound.y;
		shadow.a *= inside_mask;
		
		color = color * (1.0 - shadow.a) + shadow * shadow.a;
	}
	
	vec4 normal_texture = texture(TEXTURE,UV);
	COLOR = color * (1.0 - normal_texture.a) + normal_texture * normal_texture.a;
	
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
