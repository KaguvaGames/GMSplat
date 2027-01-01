// The finish: glow, out of focus above and below (like a small model), and the edge of the picture a little darker
precision highp float;
varying vec2 v_at;
uniform sampler2D u_near;
uniform sampler2D u_wide;
uniform vec4 u_finish;    // glow, from which brightness on, out of focus, the line that is sharp
uniform float u_gain;
uniform vec4 u_veil;      // a colour over everything, and how much
void main()
{
    vec3 c = texture2D(gm_BaseTexture, v_at).rgb, soft = texture2D(u_near, v_at).rgb, wide = texture2D(u_wide, v_at).rgb;
    float blur = clamp((abs(v_at.y - u_finish.w) - 0.20) * 3.2, 0.0, 1.0) * u_finish.z;
    c = mix(c, soft, blur);
    c = (c + max(wide - u_finish.y, 0.0) * u_finish.x) * u_gain;
    float grey = dot(c, vec3(0.3, 0.59, 0.11));
    c = mix(vec3(grey), c, 1.10);
    c = mix(c, c * c * (3.0 - 2.0 * min(c, 1.0)), 0.28);
    vec2 d = v_at - 0.5;
    c *= 1.0 - 0.55 * dot(d, d);
    c = mix(c, u_veil.rgb, u_veil.a);
    gl_FragColor = vec4(c, 1.0);
}
