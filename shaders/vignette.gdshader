shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.7, 0.0, 0.0, 1.0);
uniform float radius : hint_range(0.0, 1.5) = 0.55;
uniform float softness : hint_range(0.01, 1.0) = 0.45;
uniform float intensity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    float dist = length(UV - vec2(0.5, 0.5)) * 2.0;
    float edge = smoothstep(radius - softness, radius, dist);
    COLOR = vec4(vignette_color.rgb, edge * intensity);
}   