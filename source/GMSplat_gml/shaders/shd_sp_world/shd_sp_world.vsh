// The surroundings: a ball around the camera. The pixel shader finds the floor by itself
attribute vec3 in_Position;
varying vec3 v_way;
void main()
{
    v_way = in_Position;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
