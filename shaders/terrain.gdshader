shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 ground_base : source_color = vec4(0.18, 0.29, 0.20, 1.0);
uniform float detail_scale : hint_range(2.0, 80.0) = 24.0;

float hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 23.45);
    return fract(p.x * p.y);
}

float value_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
    float macro = value_noise(UV * detail_scale * 0.18);
    float micro = value_noise(UV * detail_scale);
    float variation = (macro - 0.5) * 0.16 + (micro - 0.5) * 0.055;
    ALBEDO = max(ground_base.rgb * (1.0 + variation), vec3(0.0));
    ROUGHNESS = 0.96;
}
