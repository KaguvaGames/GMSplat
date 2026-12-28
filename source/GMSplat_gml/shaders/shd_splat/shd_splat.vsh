// GMSplat: one triangle for each splat, around the ellipse that the splat covers on the screen (docs/HANDOFF.md)
precision highp float;
attribute vec3 in_Position;       // the corner, and which of the sorted splats

uniform sampler2D u_splats;       // 5 pixels for each: x, y, z (24 bits each) with a scale beside each, the turn, the colour
uniform sampler2D u_order;        // the numbers of the splats, the farthest first
uniform vec4 u_sizes;             // splats across, 1 / width, 1 / height of u_splats, 1 / height of u_order
uniform vec3 u_low;
uniform vec3 u_range;
uniform vec4 u_scale;             // the smallest scale, range of the scales, how large splats are drawn, the first number of this part
uniform vec4 u_view;              // width and height in pixels, the smallest and largest size in pixels
uniform vec4 u_reveal;            // x, y, z, radius
uniform vec4 u_reveal_edge;       // width of the edge, its colour

varying vec2 v_at;
varying vec4 v_colour;

vec4 pixel(vec2 at) { return texture2DLod(u_splats, (at + 0.5) * u_sizes.yz, 0.0); }
float whole(vec3 c) { vec3 b = floor(c * 255.0 + 0.5); return b.x + b.y * 256.0 + b.z * 65536.0; }

void main()
{
    gl_Position = vec4(0.0, 0.0, 2.0, 1.0); // nowhere
    v_at = vec2(0.0);
    v_colour = vec4(0.0);

    if (u_scale.z <= 0.0) return; // the draw that only sets the textures

    float slot = in_Position.z + u_scale.w;
    float line = floor(slot / 2048.0);
    float id = whole(texture2DLod(u_order, vec2((slot - line * 2048.0 + 0.5) / 2048.0, (line + 0.5) * u_sizes.w), 0.0).rgb);
    float row = floor(id / u_sizes.x);
    vec2 at = vec2((id - row * u_sizes.x) * 5.0, row);
    vec4 a = pixel(at), b = pixel(at + vec2(1.0, 0.0)), c = pixel(at + vec2(2.0, 0.0)), q = pixel(at + vec2(3.0, 0.0)), colour = pixel(at + vec2(4.0, 0.0));

    vec3 place = u_low + vec3(whole(a.rgb), whole(b.rgb), whole(c.rgb)) / 16777215.0 * u_range;
    vec3 size = exp(vec3(a.a, b.a, c.a) * u_scale.y + u_scale.x) * u_scale.z;

    if (u_reveal.w >= 0.0)
    {
        // a wave that runs outwards: nothing outside of it, bright dots at its edge
        float t = clamp((u_reveal.w - distance(place, u_reveal.xyz)) / u_reveal_edge.x, 0.0, 1.0);
        if (t <= 0.0) return;
        float fresh = 1.0 - t;
        size = mix(min(size, vec3(0.004 * u_reveal_edge.x)), size, t * t * t);
        colour.rgb = mix(colour.rgb, u_reveal_edge.yzw, fresh * fresh);
    }

    vec4 clip = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(place, 1.0);
    if (clip.w <= 0.0) return;

    // the splat's axes on the screen, in pixels: how x / w and y / w change along each of them
    q = normalize(floor(q * 255.0 + 0.5) - 128.0);
    vec3 r0 = vec3(1.0 - 2.0 * (q.y * q.y + q.z * q.z), 2.0 * (q.x * q.y + q.z * q.w), 2.0 * (q.x * q.z - q.y * q.w)) * size.x;
    vec3 r1 = vec3(2.0 * (q.x * q.y - q.z * q.w), 1.0 - 2.0 * (q.x * q.x + q.z * q.z), 2.0 * (q.y * q.z + q.x * q.w)) * size.y;
    vec3 r2 = vec3(2.0 * (q.x * q.z + q.y * q.w), 2.0 * (q.y * q.z - q.x * q.w), 1.0 - 2.0 * (q.x * q.x + q.y * q.y)) * size.z;
    vec4 c0 = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(r0, 0.0);
    vec4 c1 = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(r1, 0.0);
    vec4 c2 = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(r2, 0.0);
    vec2 middle = clip.xy / clip.w, half_view = u_view.xy * 0.5 / clip.w;
    vec2 p0 = (c0.xy - middle * c0.w) * half_view;
    vec2 p1 = (c1.xy - middle * c1.w) * half_view;
    vec2 p2 = (c2.xy - middle * c2.w) * half_view;

    // the ellipse: the spread along x, along y, and together
    float xx = p0.x * p0.x + p1.x * p1.x + p2.x * p2.x + u_view.z;
    float yy = p0.y * p0.y + p1.y * p1.y + p2.y * p2.y + u_view.z;
    float xy = p0.x * p0.y + p1.x * p1.y + p2.x * p2.y;
    float mean = (xx + yy) * 0.5, turn = length(vec2((xx - yy) * 0.5, xy));
    float large = sqrt(mean + turn), small = sqrt(max(mean - turn, u_view.z));
    vec2 axis = abs(xy) > 0.0001 ? normalize(vec2(xy, mean + turn - xx)) : (xx >= yy ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
    if (colour.a * large * small < 0.004) return;
    large = min(large, u_view.w);
    small = min(small, u_view.w);

    v_at = in_Position.xy * 2.8284;
    vec2 offset = axis * (v_at.x * large) + vec2(-axis.y, axis.x) * (v_at.y * small);
    v_colour = colour;
    gl_Position = vec4(clip.xy + offset / half_view, clip.zw);
}
