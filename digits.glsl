#version 300 es

precision mediump float;
out vec4 fragColor;
uniform vec2 u_resolution;

float rect(in vec2 center, in vec2 halfSize, in vec2 uv) {
    vec2 d = abs(uv - center) - halfSize; // signed distance from uv to the rect edges
    return step(max(d.x, d.y), 0.); // 1 if max <= 0 (means the uv is inside) else 0
}

const vec2 text_screen_size = vec2(80.,45.);
const vec2 text_font_size = 1. / text_screen_size;
const vec2 text_point_size = text_font_size / vec2(5., 6.); // 5 segments horizontally, 6 segments vertically, 1 segment is for space around the digit

// HELPER: convert (col, row) to UV coord of the top,left corner
vec2 text_pos_to_uv_pos(vec2 text_pos) {
    return text_font_size * vec2(text_pos.x, text_screen_size.y - text_pos.y); 
}

const int DIGIT_COUNT   = 11;
const int SEG_PER_DIGIT = 5;
int DIGIT_SEG_COUNT[DIGIT_COUNT] = int[DIGIT_COUNT] (4,1,5,4,3,5,5,2,5,5,1);
vec4 DIGIT_SEGMENTS[DIGIT_COUNT * SEG_PER_DIGIT] = vec4[DIGIT_COUNT * SEG_PER_DIGIT](
    // 0 
    vec4(vec2(2.5, -1.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(1.0, -3.0), vec2(1., 3.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(4.0, -3.0), vec2(1., 3.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -5.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(.0),
    // 1
    vec4(vec2(3.0, -3.0), vec2( 2., 5.) * .5) * vec4(text_point_size, text_point_size),
    vec4(.0),
    vec4(.0),
    vec4(.0),
    vec4(.0),
    // 2
    vec4(vec2(2.5, -1.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -5.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -3.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(4.0, -2.0), vec2(1., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(1.0, -4.0), vec2(1., 1.) * .5) * vec4(text_point_size, text_point_size),

    // 3
    vec4(vec2(2.0, -1.0), vec2(3., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.0, -5.0), vec2(3., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -3.0), vec2(2., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(4.0, -3.0), vec2(1., 5.) * .5) * vec4(text_point_size, text_point_size),
    vec4(0.),
    // 4
    vec4(vec2(4.0, -3.0), vec2(1., 5.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(1.0, -1.5), vec2(1., 2.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.0, -3.0), vec2(3., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(-0.),
    vec4(-0.),

    vec4(vec2(2.5, -1.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -5.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -3.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(1.0, -2.0), vec2(1., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(4.0, -4.0), vec2(1., 1.) * .5) * vec4(text_point_size, text_point_size),

    vec4(vec2(2.5, -1.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(2.5, -5.0), vec2(4., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(3.0, -3.0), vec2(3., 1.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(1.0, -3.0), vec2(1., 3.) * .5) * vec4(text_point_size, text_point_size),
    vec4(vec2(4.0, -4.0), vec2(1., 1.) * .5) * vec4(text_point_size, text_point_size),
    // 7
    vec4(4., -3, vec2(1., 5.) *.5)* vec4(text_point_size, text_point_size),
    vec4(2, -1., vec2(3., 1.) *.5)* vec4(text_point_size, text_point_size),
    vec4(0.),
    vec4(0.),
    vec4(0.),
    // 8
    vec4(2.5, -1., vec2(4., 1.) *.5)* vec4(text_point_size, text_point_size),
    vec4(1., -3., vec2(1., 3.) * .5)* vec4(text_point_size, text_point_size),
    vec4(4., -3., vec2(1., 3.) * .5)* vec4(text_point_size, text_point_size),
    vec4(2.5, -5.,vec2( 4., 1.) * .5)* vec4(text_point_size, text_point_size),
    vec4(2.5, -3, vec2(2., 1.) *.5)* vec4(text_point_size, text_point_size),
    // 9
    vec4(2.5, -1., vec2(4., 1.) *.5)* vec4(text_point_size, text_point_size),
    vec4(1., -2.5, vec2(1., 2.) * .5)* vec4(text_point_size, text_point_size),
    vec4(4., -3., vec2(1., 3.) * .5)* vec4(text_point_size, text_point_size),
    vec4(2.5, -5.,vec2( 4., 1.) * .5)* vec4(text_point_size, text_point_size),
    vec4(2.5, -3, vec2(2., 1.) *.5)* vec4(text_point_size, text_point_size),
    // -
    vec4(3, -3., vec2(3.5, 1.) *.5)* vec4(text_point_size, text_point_size),
    vec4(-1e9),
    vec4(-1e9),
    vec4(-1e9),
    vec4(-1e9)
);

float render_glyph(in int g, in vec2 uv) {
    float r = .0;
    int ofs = SEG_PER_DIGIT * g;

    for (int i = 0; i < DIGIT_SEG_COUNT[g]; i++) {
        vec4 seg = DIGIT_SEGMENTS[ofs + i];
        vec2 d = abs(uv - seg.xy) - seg.zw;
        r += step(max(d.x, d.y), 0.);
    }
    return r;
}

float print_int_2(vec2 text_pos, int v, vec2 uv) {
    const int MAX_DIGITS = 10; // 9 = sign
    int digits[MAX_DIGITS];
    vec2 pos = text_pos_to_uv_pos(text_pos);
    int len = 0;
    float r = 0.;
    
    // sign 
    if (v < 0) {
        r+=render_glyph(10, uv - pos);
        pos.x += text_font_size.x;
        v = -v;
    }
    
    int tmp = v;
    do {
        digits[len++] = tmp%10;
        tmp /= 10;
    } while(tmp > 0);
    
    
    // len += int(floor(log(float(v))/log(10.)) + 1.0); // floor(log10(x)) + 1, log10(x) = log(x) / log(10)

    // render digits from left to right 
    for (int i = len - 1; i >= 0; --i) {
        r += render_glyph(digits[i], uv-pos);
        pos.x += text_font_size.x;
    }
    
    return r;
}

void main () {
    vec2 uv = gl_FragCoord.xy / u_resolution; 

    vec3 c0 = vec3(.0);
    vec3 c1 = vec3(.9, .4,.4);
    vec3 c2 = vec3(.4, .4,.4);

    vec3 c = c0;
    c = mix(c, c1, print_int_2(vec2(0.,10.), -12389, uv));
    
    fragColor = vec4(c, 1.);
}