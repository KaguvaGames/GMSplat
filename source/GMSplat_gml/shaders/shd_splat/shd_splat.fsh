precision highp float;
uniform vec4 u_tint; // multiplies the colour (premultiplied by nothing), and how solid everything is
varying vec2 v_at;
varying vec4 v_colour;
void main()
{
    float d = dot(v_at, v_at);
    if (d > 8.0) discard;
    float a = v_colour.a * exp(-0.5 * d) * u_tint.a;
    gl_FragColor = vec4(v_colour.rgb * u_tint.rgb * a, a);
}
