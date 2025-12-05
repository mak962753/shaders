#version 300 es

precision mediump float;

out vec4 Color;
uniform vec2 u_resolution;

const int SHAPE_SPHERE = 1;

struct Shape {
    int type;

    vec3 v1;
    float f1;

    vec3 color;
};

Shape sphere = Shape(SHAPE_SPHERE, vec3(0., 0.3, -3.), .3, vec3(1.0, 0.4, 0.3));
float sdfSphere(vec3 p, vec3 center, float radius) {
    return length(p - center) - radius;
}
float sdf(vec3 p, Shape s) {
    if (s.type == SHAPE_SPHERE) {
        return sdfSphere(p, s.v1, s.f1);
    }
    return 100.;
}

const float EPS = 0.0001;
vec3 ex = vec3(EPS,0., 0.);
vec3 ey = vec3(0. ,EPS, 0.);
vec3 ez = vec3(0., 0., EPS);

vec3 shapeNorm(vec3 p, Shape s) {
    float dx = sdf(p + ex, s) - sdf(p - ex, s);
    float dy = sdf(p + ey, s) - sdf(p - ey, s);
    float dz = sdf(p + ez, s) - sdf(p - ez, s);
    return normalize(vec3(dx, dy, dz));
}

vec3 shade(vec3 norm, vec3 color) {
    // 1. light setup 
    vec3 lightDir = normalize(vec3(0.5, -1., 1.));

    // 2. diffuse term  
    float diff = dot(lightDir, norm); //- we may  clamp to [0, 1] with max(..., 0) 

    // 3. ambient 
    float amb = 0.2; // global ambient 

    // 4. specular bump 
    float spec = pow(max(dot(norm, -lightDir), 0.), 16.);

    // combine all 
    vec3 lit = color * (diff + amb) + spec;

    return clamp(lit, 0., 1.);
}

const float CAM_FOV = 1.3;

void main() {
    vec2 uv = 2.*(gl_FragCoord.xy / u_resolution) - 1.; // scale to [-1, 1]
    uv.x *= u_resolution.x / u_resolution.y;

    vec3 ro = vec3(0., 0.15, 0.1); // camera position
    vec3 ta = vec3(0., 0., -1.);            // camera - points to 

    vec3 ww = normalize(ta - ro);  // forward direction 
    vec3 uu = normalize(cross(ww, vec3(0., 1., 0.))); // right direction 
    vec3 vv = normalize(cross(ww, uu)); // up direction 

    vec3 rd = normalize(uu * uv.x + vv * uv.y + CAM_FOV * ww); // ray direction

    // colors
    vec3 c0 = vec3(1.);
    vec3 c;

    // ray marcher 
    float t = 0.;

    const int RM_MAX_STEPS = 128;
    const float RM_MIN_DIST = 0.001;
    const float RM_MAX_DIST = 10.;

    for (int i = 0; i < RM_MAX_STEPS; ++i) {
        vec3 p = ro + t * rd; // point along ray 

        float d = sdf(p, sphere);

        if (d <= RM_MIN_DIST) {
            c = shade(shapeNorm(p, sphere), sphere.color);
            break;
        }
        
        t += d;

        if (t > RM_MAX_DIST) {
            c = c0;
            break;
        }
    }

    float xx = -length(uv-vec2(0.5)) + 0.1;
    c = mix(c, vec3(0.4), step(0., xx));

    Color = vec4(c, 1.);
}
