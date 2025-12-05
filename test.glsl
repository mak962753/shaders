precision highp float;

uniform float u_time;
uniform vec2 u_resolution;
uniform vec2 u_mouse;

float circle(vec2 pos, float r, vec2 uv) {
    float r1 = length(uv - pos);
    return 1. - step(r, r1);
}
float rect(vec2 center, vec2 size, vec2 uv) {
    vec2 size_2 = size / 2.;
    vec2 tl = center - size_2;
    vec2 br = center + size_2;
    float x = step(tl.x, uv.x) - step(br.x, uv.x);
    float y = step(tl.y, uv.y) - step(br.y, uv.y);
    return x*y;
}
mat2 getRotation(float angle) {
    return mat2(
        cos(angle), -sin(angle),
        sin(angle), cos(angle)
    ); 
}

vec2 rotate_point(vec2 point, vec2 origin, mat2 rotation) {
    return (point - origin) * rotation + origin;
}

float plot_line_y(float y, vec2 uv) {
    return smoothstep(0.01, 0., abs(y - uv.y)); 
} 

void main() {
    vec2 uv = gl_FragCoord.xy/u_resolution.xy; 

    vec3 color_bg = vec3(uv.x);
    vec3 color_c = vec3(1.0, 0.0,.0);
    vec3 color_r = vec3(0.0, 1.0,.0);
    vec3 color_l = vec3(0.,0., 1.);

    float c1 = circle(vec2(0.5), 0.2, uv);
    float r1 = rect(vec2(0.5, 0.8), vec2(0.2, 0.2), rotate_point(uv, vec2(0.5, 0.8), getRotation(0.)));

    float l1 = plot_line_y(uv.x, uv);
    // float l1 = plot_line_y(rotate_point(uv, vec2(0.5, 0.5), getRotation(0.1)).y, uv);
    vec3 color = mix(color_bg, color_c, c1);
    color = mix(color, color_r, r1);
    color = mix(color, color_l, l1);
    gl_FragColor = vec4(color, 1.0);
}