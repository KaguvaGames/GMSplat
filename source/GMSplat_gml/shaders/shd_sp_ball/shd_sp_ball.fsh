precision highp float;
varying vec3 v_normal;
varying vec3 v_view;
uniform vec3 u_colour;
void main()
{
    vec3 n = normalize(v_normal), e = normalize(v_view), r = reflect(-e, n);
    vec3 sun = normalize(vec3(0.4, -0.5, 0.8));
    float up = n.z * 0.5 + 0.5, rim = pow(1.0 - max(dot(n, e), 0.0), 4.0);
    vec3 sky = mix(vec3(0.20, 0.11, 0.06), vec3(0.55, 0.45, 0.42), smoothstep(-0.3, 0.6, r.z));
    vec3 c = u_colour * (mix(vec3(0.24, 0.15, 0.10), vec3(0.42, 0.40, 0.44), up) + vec3(1.0, 0.93, 0.8) * 0.62 * pow(dot(n, sun) * 0.5 + 0.5, 2.0));
    c = mix(c, sky, 0.12 + 0.6 * rim) + vec3(1.0, 0.96, 0.9) * pow(max(dot(r, sun), 0.0), 90.0);
    gl_FragColor = vec4(c, 1.0);
}
