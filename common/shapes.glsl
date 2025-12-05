
float rect(vec2 center, vec2 size, vec2 uv) {
    vec2 size_2 = size / 2.;
    vec2 tl = center - size_2;
    vec2 br = center + size_2;
    float x = step(tl.x, uv.x) - step(br.x, uv.x);
    float y = step(tl.y, uv.y) - step(br.y, uv.y);
    return x*y;
}