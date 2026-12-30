shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 asphalt_base : source_color = vec4(0.055, 0.061, 0.068, 1.0);
uniform float grain_scale : hint_range(8.0, 256.0) = 92.0;
uniform float roughness_value : hint_range(0.2, 1.0) = 0.88;
uniform float grain_strength : hint_range(0.0, 0.15) = 0.035;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise21(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
    float broad = noise21(UV * grain_scale * 0.12);
    float fine = noise21(UV * grain_scale);
    float grain = (fine - 0.5) * grain_strength + (broad - 0.5) * grain_strength * 0.5;
    ALBEDO = max(asphalt_base.rgb + vec3(grain), vec3(0.0));
    ROUGHNESS = clamp(roughness_value + (fine - 0.5) * 0.06, 0.2, 1.0);
    METALLIC = 0.0;
}
