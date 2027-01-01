shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 ground_base : source_color = vec4(0.18, 0.29, 0.20, 1.0);
uniform float detail_scale : hint_range(8.0, 120.0) = 42.0;
uniform float relief_strength : hint_range(0.0, 0.15) = 0.035;

varying vec3 world_position;

float hash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float n000 = hash31(i);
    float n100 = hash31(i + vec3(1.0,0.0,0.0));
    float n010 = hash31(i + vec3(0.0,1.0,0.0));
    float n110 = hash31(i + vec3(1.0,1.0,0.0));
    float n001 = hash31(i + vec3(0.0,0.0,1.0));
    float n101 = hash31(i + vec3(1.0,0.0,1.0));
    float n011 = hash31(i + vec3(0.0,1.0,1.0));
    float n111 = hash31(i + vec3(1.0,1.0,1.0));
    return mix(mix(mix(n000,n100,f.x),mix(n010,n110,f.x),f.y),
               mix(mix(n001,n101,f.x),mix(n011,n111,f.x),f.y),f.z);
}

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float broad = noise3(world_position * 0.035);
    float medium = noise3(world_position * 0.14);
    VERTEX.y += ((broad - 0.5) * 0.24 + (medium - 0.5) * 0.045) * relief_strength / 0.035;
}

void fragment() {
    vec3 p = world_position;
    float macro = noise3(p * 0.075);
    float mid = noise3(p * 0.48);
    float fine = noise3(p * detail_scale * 0.055);
    float pebble = noise3(p * detail_scale * 0.24);
    float slope = 1.0 - clamp(NORMAL.y, 0.0, 1.0);
    vec3 grass = ground_base.rgb * vec3(0.88, 1.04, 0.82);
    vec3 dry_soil = ground_base.rgb * vec3(1.18, 0.91, 0.68);
    vec3 stone = ground_base.rgb * vec3(0.66, 0.72, 0.76);
    float dry_mask = smoothstep(0.48, 0.76, macro + mid * 0.18);
    float rock_mask = smoothstep(0.34, 0.72, slope + (1.0 - macro) * 0.30);
    vec3 base = mix(grass, dry_soil, dry_mask * 0.32);
    base = mix(base, stone, rock_mask * 0.48);
    float mottling = (fine - 0.5) * 0.16 + (pebble - 0.5) * 0.065;
    ALBEDO = max(base * (1.0 + mottling), vec3(0.0));
    ROUGHNESS = mix(0.88, 0.99, pebble);
    SPECULAR = 0.18;
}
