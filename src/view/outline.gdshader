shader_type spatial;
render_mode cull_front, unshaded;

void vertex() {
	// Increase outline offset for visibility at gameplay distance
	VERTEX += NORMAL * 0.25;
}

void fragment() {
	// Dark outline color for comic-book look
	ALBEDO = vec3(0.05, 0.05, 0.07);
}