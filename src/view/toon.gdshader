shader_type spatial;

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float intensity;
	// Higher contrast steps for comic-book cel-shaded look
	if (ndl > 0.7) {
		intensity = 1.2;  // Bright highlight
	} else if (ndl > 0.4) {
		intensity = 0.8;  // Mid tone
	} else if (ndl > 0.1) {
		intensity = 0.4;  // Shadow
	} else {
		intensity = 0.15; // Deep shadow
	}
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * intensity;
}