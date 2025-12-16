shader_type spatial;
render_mode unshaded;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D texture_albedo : source_color;
uniform float emission_strength : hint_range(0.0, 10.0) = 1.0;
uniform float pulse_speed : hint_range(0.0, 10.0) = 1.0;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.1;

void fragment() {
    vec4 albedo_tex = texture(texture_albedo, UV);
    ALBEDO = albedo.rgb * albedo_tex.rgb;

    float pulse = sin(TIME * pulse_speed) * pulse_amount + (1.0 - pulse_amount);
    EMISSION = ALBEDO * emission_strength * pulse;
}