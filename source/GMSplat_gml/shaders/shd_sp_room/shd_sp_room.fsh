precision highp float;
varying vec3 v_way;
uniform vec3 u_eye;
uniform vec4 u_shadow[24]; // x, y, radius, how dark

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1130)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
// a warm evening, and lamps out of focus
vec3 room(vec3 w)
{
    vec3 c = mix(vec3(0.105, 0.062, 0.055), vec3(0.022, 0.028, 0.05), smoothstep(-0.1, 0.65, w.z));
    c += vec3(0.26, 0.135, 0.06) * exp(-7.0 * abs(w.z)) * (0.55 + 0.45 * sin(atan(w.y, w.x) - 0.8));
    vec2 at = vec2(atan(w.y, w.x) * 6.3662, asin(clamp(w.z, -1.0, 1.0)) * 6.3662), cell = floor(at), f = at - cell - 0.5;
    for (float i = 0.0; i < 2.0; i += 1.0)
    {
        vec2 id = vec2(mod(cell.x, 40.0), cell.y + i * 40.0);
        float r = 0.16 + 0.2 * hash(id + 3.0), d = length(f + (vec2(hash(id), hash(id + 7.0)) - 0.5) * 0.3);
        float on = step(0.45, hash(id + 11.0)) * smoothstep(0.0, 0.8, at.y) * smoothstep(5.0, 1.5, at.y);
        c += on * mix(vec3(1.0, 0.5, 0.16), vec3(1.0, 0.8, 0.5), hash(id + 5.0)) * 0.2 * smoothstep(r, r - 0.04, d) * (0.6 + 0.4 * smoothstep(r - 0.12, r, d));
    }
    return c;
}
void main()
{
    vec3 w = normalize(v_way), c = room(w);
    if (w.z < -0.002)
    {
        float far = -u_eye.z / w.z;
        vec2 p = u_eye.xy + w.xy * far;
        float plank = floor(p.y / 0.62), across = fract(p.y / 0.62);
        float shade = hash(vec2(plank, 4.0)), grain = noise(vec2(p.x * 1.4 + shade * 70.0, p.y * 26.0)) * 0.6 + noise(vec2(p.x * 5.0, p.y * 90.0)) * 0.4;
        grain = mix(grain, 0.5, clamp(far / 14.0, 0.0, 1.0));
        vec3 wood = mix(vec3(0.17, 0.085, 0.045), vec3(0.42, 0.235, 0.125), grain * 0.65 + shade * 0.35);
        wood *= 0.55 + 0.45 * smoothstep(0.0, 0.02 + far * 0.002, min(across, 1.0 - across));
        float light = 1.15 * exp(-0.028 * dot(p, p)) + 0.12;
        for (int i = 0; i < 24; i++)
        {
            vec2 d = (p - u_shadow[i].xy - vec2(0.12, 0.08) * u_shadow[i].z) / max(u_shadow[i].z, 0.001);
            light *= 1.0 - u_shadow[i].w * exp(-1.6 * dot(d, d));
        }
        vec3 mirror = room(vec3(w.xy, -w.z));
        float shiny = 0.05 + 0.6 * pow(1.0 + w.z, 5.0);
        vec3 table = wood * light * vec3(1.1, 1.0, 0.88) + mirror * shiny;
        c = mix(table, room(normalize(vec3(w.xy, 0.01))), smoothstep(5.0, 15.0, length(p)));
    }
    gl_FragColor = vec4(c, 1.0);
}
