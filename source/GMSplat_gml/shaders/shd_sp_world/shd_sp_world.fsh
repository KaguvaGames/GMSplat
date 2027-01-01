precision highp float;
varying vec3 v_way;
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec4 u_mood;      // which, seconds, 1 = only the floor, how much the floor mirrors
uniform vec4 u_shade_x;   // a place -> where its shadow is in the picture that the sun sees
uniform vec4 u_shade_y;
uniform sampler2D u_shade;
uniform vec4 u_beat;      // party: which beat, how far into it, how bright
uniform vec4 u_dark[16];  // x, y, radius, how dark: where things touch the floor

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

vec3 rainbow(float t) { return 0.5 + 0.5 * cos(6.2832 * (t + vec3(0.0, 0.36, 0.68))); }

void main()
{
    vec3 w = normalize(v_way);
    vec3 c = sky(w, u_sun, u_mood.x);
    if (u_mood.z < 0.5)
    {
        if (u_mood.x > 1.5 && u_mood.x < 2.5)
        {
            // beams of light from above
            float round_ = atan(w.y, w.x);
            for (int i = 0; i < 7; i++)
            {
                float k = float(i);
                float lean = sin(u_mood.y * (0.5 + 0.13 * k) + k * 2.1) * 0.7;
                float at = 0.37 + k * 0.40;
                float off = abs(round_ - at - lean * (0.9 - w.z) * 0.6);
                c += rainbow(k * 0.17) * 0.42 * smoothstep(0.10, 0.0, off) * smoothstep(0.0, 0.10, w.z);
            }
        }
        gl_FragColor = vec4(c + (hash(gl_FragCoord.xy) - 0.5) / 200.0, 1.0);
        return;
    }
    if (w.z > -0.0015) discard;
    float far = -u_eye.z / w.z;
    vec3 p = u_eye + w * far;
    vec2 at = vec2(dot(p, u_shade_x.xyz) + u_shade_x.w, dot(p, u_shade_y.xyz) + u_shade_y.w);
    vec2 rim = smoothstep(vec2(0.0), vec2(0.03), at) * smoothstep(vec2(0.0), vec2(0.03), 1.0 - at);
    float lit = 1.0 - texture2D(u_shade, at).a * rim.x * rim.y;
    float touch = 1.0;
    for (int i = 0; i < 16; i++)
    {
        vec2 d = (p.xy - u_dark[i].xy) / max(u_dark[i].z, 0.001);
        touch *= 1.0 - u_dark[i].w * exp(-1.5 * dot(d, d));
    }
    float away = length(p.xy), see = 1.0;
    vec3 floor_ = vec3(0.0);
    if (u_mood.x < 0.5)
    {
        float pool = exp(-0.055 * away * away);
        floor_ = vec3(0.085, 0.165, 0.190) * (0.35 + 0.65 * touch) + vec3(0.62, 0.60, 0.53) * pool * (0.16 + 0.84 * lit) * touch * 0.62;
        floor_ *= 0.96 + 0.08 * noise(p.xy * 60.0);
        see = smoothstep(11.0, 4.0, away);
    }
    else if (u_mood.x < 2.5)
    {
        vec2 cell = floor(p.xy / 1.5), inside = abs(fract(p.xy / 1.5) - 0.5);
        float edge = smoothstep(0.485, 0.455, max(inside.x, inside.y));
        float which = hash(cell + floor(u_beat.x) * 3.17);
        float wave = 0.5 + 0.5 * sin(length(cell) * 0.9 - u_mood.y * 4.2);
        vec3 tone = rainbow(0.55 + 0.45 * which + 0.03 * length(cell));
        float on = (0.25 + 0.75 * step(0.45, which)) * (0.35 + 0.65 * exp(-2.6 * u_beat.y)) * (0.45 + 0.55 * wave);
        floor_ = mix(vec3(0.012, 0.010, 0.020), tone * on * (0.95 - 0.5 * max(inside.x, inside.y)) * 1.25 + 0.03, edge);
        floor_ *= (0.45 + 0.55 * lit) * (0.35 + 0.65 * touch);
        see = smoothstep(46.0, 16.0, away);
    }
    else
    {
        float board = floor(p.y / 0.5), across = fract(p.y / 0.5), own = hash(vec2(board, 4.0));
        float grain = noise(vec2(p.x * 1.6 + own * 70.0, p.y * 24.0)) * 0.6 + noise(vec2(p.x * 6.0, p.y * 85.0)) * 0.4;
        floor_ = mix(vec3(0.66, 0.46, 0.30), vec3(0.86, 0.68, 0.48), grain * 0.6 + own * 0.4);
        floor_ *= 0.72 + 0.28 * smoothstep(0.0, 0.025 + far * 0.002, min(across, 1.0 - across));
        floor_ *= mix(vec3(0.46, 0.50, 0.60), vec3(1.10, 1.02, 0.90), lit) * (0.40 + 0.60 * touch);
        see = smoothstep(13.0, 4.5, away);
    }
    float shine = u_mood.w * (0.25 + 0.75 * pow(1.0 + w.z, 3.0));
    gl_FragColor = vec4(floor_ + (hash(gl_FragCoord.xy) - 0.5) / 200.0, see * (1.0 - shine));
}
