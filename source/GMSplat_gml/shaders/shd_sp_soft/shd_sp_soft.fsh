// A soft picture: once across, once down
precision highp float;
varying vec2 v_at;
uniform vec2 u_step;
void main()
{
    vec4 c = vec4(0.0);
    float sum = 0.0;
    for (int i = -8; i <= 8; i++)
    {
        float k = float(i), g = exp(-k * k / 26.0);
        c += texture2D(gm_BaseTexture, v_at + u_step * k) * g;
        sum += g;
    }
    gl_FragColor = c / sum;
}
