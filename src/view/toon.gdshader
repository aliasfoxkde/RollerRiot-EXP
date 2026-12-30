shader_type spatial;

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float intensity;
	if (ndl > 0.6) {
		intensity = 1.0;
	} else if (ndl > 0.3) {
		intensity = 0.6;
	} else if (ndl > 0.0) {
		intensity = 0.3;
	} else {
		intensity = 0.1;
	}
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * intensity;
}