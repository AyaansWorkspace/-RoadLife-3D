shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 asphalt_base : source_color = vec4(0.055, 0.061, 0.068, 1.0);
uniform float grain_scale : hint_range(24.0, 220.0) = 116.0;
uniform float roughness_value : hint_range(0.2, 1.0) = 0.82;
uniform float grain_strength : hint_range(0.0, 0.15) = 0.045;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_position;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float noise21(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0,0.0)), f.x),
               mix(hash21(i + vec2(0.0,1.0)), hash21(i + vec2(1.0,1.0)), f.x), f.y);
}

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = world_position.xz;
    float broad = noise21(p * 0.19);
    float aggregate = noise21(p * 2.8);
    float fine = noise21(p * grain_scale * 0.085);
    float fleck = hash21(floor(p * grain_scale * 0.55));
    float grain = (fine - 0.5) * grain_strength + (aggregate - 0.5) * 0.026;
    float patch = smoothstep(0.28, 0.78, broad) * 0.035;
    vec3 asphalt = asphalt_base.rgb + vec3(grain + (fleck - 0.5) * 0.018 - patch);
    ALBEDO = max(asphalt, vec3(0.0));
    ROUGHNESS = mix(clamp(roughness_value + (fine - 0.5) * 0.08, 0.2, 1.0), 0.34, wetness);
    METALLIC = 0.0;
    SPECULAR = mix(0.22, 0.52, wetness);
}
