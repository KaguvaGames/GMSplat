precision highp float;
varying vec3 v_normal;
varying vec3 v_place;
varying vec4 v_colour;    // alpha: how glossy
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec4 u_mood;      // which, seconds, 1 = sand, how thick the haze is
uniform vec4 u_tone;      // multiplies the colour; how much it glows
uniform vec3 u_sun_tone;
uniform vec4 u_shade_x;
uniform vec4 u_shade_y;
uniform sampler2D u_shade;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1130)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float layers(vec2 p)
{
    float a = noise(p) * 0.5;
    a += noise(p * 2.03 + 7.1) * 0.25;
    a += noise(p * 4.11 + 3.7) * 0.125;
    a += noise(p * 8.07 + 1.3) * 0.0625;
    return a;
}
// What a look into the distance sees. mood: 0 = a dark studio, 1 = the desert in the evening, 2 = a party, 3 = a light morning
vec3 sky(vec3 w, vec3 sun, float mood)
{
    vec3 c = vec3(0.0);
    if (mood < 0.5)
    {
        c = mix(vec3(0.060, 0.135, 0.165), vec3(0.010, 0.020, 0.034), smoothstep(0.0, 0.75, w.z));
        c += vec3(0.055, 0.120, 0.135) * exp(-5.0 * abs(w.z));
    }
    else if (mood < 1.5)
    {
        float near_sun = max(dot(w, sun), 0.0), up = max(w.z, 0.0);
        c = mix(vec3(0.98, 0.60, 0.33), vec3(0.72, 0.42, 0.45), smoothstep(0.0, 0.16, up));
        c = mix(c, vec3(0.20, 0.27, 0.50), smoothstep(0.10, 0.55, up));
        vec2 at = w.xy / (up + 0.12);
        float veil = smoothstep(0.42, 0.72, layers(vec2(at.x * 0.55 + at.y * 0.2, at.y * 1.7)));
        c = mix(c, vec3(1.0, 0.66, 0.50), veil * 0.55 * smoothstep(0.03, 0.2, up));
        c += vec3(1.0, 0.62, 0.28) * (0.35 * pow(near_sun, 6.0) + 0.5 * pow(near_sun, 60.0));
        c += vec3(1.0, 0.85, 0.6) * smoothstep(0.9990, 0.9994, near_sun) * 1.5;
    }
    else if (mood < 2.5)
    {
        c = mix(vec3(0.085, 0.030, 0.140), vec3(0.016, 0.010, 0.040), smoothstep(-0.05, 0.6, w.z));
        c += vec3(0.20, 0.05, 0.24) * exp(-8.0 * abs(w.z));
    }
    else
    {
        c = mix(vec3(0.93, 0.80, 0.68), vec3(0.46, 0.66, 0.78), smoothstep(-0.05, 0.75, w.z));
    }
    return c;
}

void main()
{
    vec3 n = normalize(v_normal), way = u_eye - v_place;
    float far = length(way);
    vec3 e = way / far, colour = v_colour.rgb * u_tone.rgb;
    float lit = 1.0, gloss = v_colour.a;
    if (u_mood.z > 0.5)
    {
        // sand: ripples across the wind, grains, and the shadows of everything on it
        vec2 at = vec2(dot(v_place, u_shade_x.xyz) + u_shade_x.w, dot(v_place, u_shade_y.xyz) + u_shade_y.w);
        vec2 rim = smoothstep(vec2(0.0), vec2(0.04), at) * smoothstep(vec2(0.0), vec2(0.04), 1.0 - at);
        lit = 1.0 - texture2D(u_shade, at).a * rim.x * rim.y * 0.92;
        float bend = layers(v_place.xy * 0.35) * 9.0, near_ = smoothstep(26.0, 3.0, far);
        float line = v_place.x * 7.0 + v_place.y * 2.5 + bend * 1.6;
        n = normalize(n + vec3(0.94, 0.33, 0.0) * cos(line) * 0.20 * near_ + vec3(noise(v_place.xy * 2.1) - 0.5, noise(v_place.yx * 2.3 + 5.0) - 0.5, 0.0) * 0.22);
        colour *= 0.90 + 0.20 * noise(v_place.xy * 0.7) + 0.16 * (hash(floor(v_place.xy * 90.0)) - 0.5) * smoothstep(9.0, 1.0, far);
    }
    vec3 r = reflect(-e, n);
    float side = dot(n, u_sun), rim_ = pow(1.0 - max(dot(n, e), 0.0), 4.0);
    vec3 above = sky(vec3(0.3, 0.2, 0.93), u_sun, u_mood.x), around = sky(normalize(vec3(n.xy + 0.001, 0.06)), u_sun, u_mood.x);
    vec3 dim = mix(around * 0.55, above, n.z * 0.5 + 0.5) * 1.05 + 0.05;
    float direct = u_mood.z > 0.5 ? smoothstep(-0.02, 0.75, side) : max(side * 0.85 + 0.15, 0.0);
    vec3 c = colour * (dim + u_sun_tone * direct * lit);
    vec3 mirror = sky(normalize(vec3(r.xy, abs(r.z) + 0.02)), u_sun, u_mood.x);
    c = mix(c, mirror * (0.5 + 0.5 * colour) * 1.5, gloss * (0.12 + 0.75 * rim_));
    c += u_sun_tone * gloss * pow(max(dot(r, u_sun), 0.0), 20.0 + 200.0 * gloss) * 0.9;
    c += around * rim_ * 0.35 * (1.0 - u_mood.z);
    c = mix(c, colour * 1.5, u_tone.a);
    if (u_mood.w > 0.0)
    {
        float haze = 1.0 - exp(-far * u_mood.w);
        c = mix(c, sky(normalize(vec3(-e.xy, max(-e.z, 0.0) * 0.5 + 0.005)), u_sun, u_mood.x), haze);
    }
    gl_FragColor = vec4(c + (hash(gl_FragCoord.xy) - 0.5) / 200.0, 1.0);
}
