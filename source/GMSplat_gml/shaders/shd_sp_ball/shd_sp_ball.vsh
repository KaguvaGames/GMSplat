attribute vec3 in_Position;
varying vec3 v_normal;
varying vec3 v_view;
uniform vec3 u_eye;
void main()
{
    vec4 p = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_normal = in_Position;
    v_view = u_eye - p.xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
