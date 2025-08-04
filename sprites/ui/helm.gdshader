shader_type canvas_item;

uniform float darkness_threshold = 0.2;   // Fully transparent below this
uniform float fade_range = 0.3;           // Range above threshold to smoothly fade in

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);

	// Calculate perceptual brightness (more accurate)
	float brightness = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));

	// Compute alpha based on brightness
	// Fully transparent if below threshold
	// Fully opaque if above threshold + fade_range
	// Smooth transition in between
	float alpha = smoothstep(darkness_threshold, darkness_threshold + fade_range, brightness);

	// Apply the alpha to the texture's original color
	COLOR = vec4(tex_color.rgb, tex_color.a * alpha);
}
