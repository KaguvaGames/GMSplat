# GMSplat: the guide

A **cloud** is a number: the splats of one scan in memory. A **SplatView** draws it. z goes up. Functions that fail return a negative `SplatError` (or `undefined`), and `splat_last_error()` says why in words.

## Loading

| | |
|---|---|
| `splat_load(path, [format])` | loads now, returns the cloud. In browsers use the next one |
| `splat_load_async(path, callback, [format])` | loads on its own thread, then calls `callback(cloud, message)`. The cloud is negative when it failed. Returns `false` when the file is not there |
| `splat_async_event()` | browsers only: call it in the **Async - Save/Load** event of one object |
| `splat_load_buffer(buffer, [offset], [size], [format])` | from a buffer, such as a download |

`SplatFormat`: `Auto` (found from the file itself), `Ply`, `Splat`, `Spz`.

```gml
splat_load_async("museum.spz", function(_cloud, _message)
{
    if (_cloud < 0) { show_debug_message(_message); return; }
    cloud = _cloud;
    view = new SplatView(cloud);
});
```

**Lies on its side or upside down?** Programs don't agree which way is up. Turn it once:

```gml
splat_cloud_transform(cloud, matrix_build(0, 0, 0, 180, 0, 0, 1, 1, 1));
```

## Drawing: SplatView

`new SplatView(cloud)`, then `draw()` in a Draw event, with your 3D camera set, **after** your solid models. It uses the world matrix too, so one cloud can stand in several places, with one view for each. `destroy()` frees its textures. The cloud stays.

| Variable | |
|---|---|
| `size` | 1. How large each splat is drawn: 0.15 shows the dots |
| `tint`, `alpha` | `c_white`, 1 |
| `reveal_radius` | -1 = all of it. From 0 on, only what is inside this ball: let it grow and the scan appears in a wave |
| `reveal_x`, `reveal_y`, `reveal_z` | the ball's middle |
| `reveal_width`, `reveal_color` | how wide the bright edge is, and its colour |
| `wait` | `false`. `true`: every picture waits for its own order. For videos and screenshots |
| `cull` | `true`: leaves out what the camera doesn't see |
| `drawn`, `error` | read them: how many splats were drawn, and why nothing was |

A scan that appears:

```gml
// Step
if (view.reveal_radius >= 0) view.reveal_radius += delta_time / 1000000 * 3;
if (view.reveal_radius > 20) view.reveal_radius = -1;
```

## Asking

| | |
|---|---|
| `splat_cloud_get_info(cloud)` | a struct: `count`, `format`, `degree`, `version`, `bounds` `[x1, y1, z1, x2, y2, z2]`, `focus` `[x, y, z, radius]`: the middle, and a ball with 90 of 100 splats in it, good for a first camera |
| `splat_cloud_get_size(cloud)` | how many splats |
| `splat_cloud_raycast(cloud, x, y, z, dx, dy, dz, distance, solid)` | where a ray meets the scan: `distance`, `x`, `y`, `z`, `colour`, or `undefined`. `solid` is 0 to 1: how much light must be stopped there. 0.5 is good |

Standing on a scan:

```gml
var _hit = splat_cloud_raycast(cloud, x, y, z + 1, 0, 0, -1, 5, 0.5);
if (_hit != undefined) z = _hit.z;
```

The first ray after a change is slow (it sorts the splats into boxes), the others are fast. A ray knows the cloud's own places: when you draw with a world matrix, turn the ray back with its inverse.

## Changing

| | |
|---|---|
| `splat_cloud_transform(cloud, matrix)` | moves, turns, mirrors and scales the splats. The same scale on all axes |
| `splat_cloud_crop_box(cloud, x1, y1, z1, x2, y2, z2, inside)` | `inside` = `true` keeps what is in the box, `false` what is outside. Returns how many went |
| `splat_cloud_crop_ball(cloud, x, y, z, radius, inside)` | the same with a ball |
| `splat_cloud_remove_faint(cloud, alpha)` | removes splats fainter than this, 0 to 1 |
| `splat_cloud_reduce(cloud, count)` | keeps those that add most to the picture |
| `splat_cloud_append(cloud, second)` | puts a copy of the second cloud into the first, so they are sorted together |
| `splat_cloud_copy(cloud)`, `splat_cloud_destroy(cloud)`, `splat_cloud_exists(cloud)` | |

A view notices changes by itself, and fills its textures again.

## Saving

`splat_save(cloud, path, [format], [level])` writes `.spz` (small) or `.splat`. `level` is 1 to 19: higher is smaller and slower. `splat_save_buffer(cloud, [format], [level])` gives a buffer instead. Browsers save only `.splat`.

## Splats of your own

A `.splat` file is 32 bytes for each splat: `x, y, z` and the three sizes as `buffer_f32`, then red, green, blue, alpha as `buffer_u8`, then the turn `w, x, y, z` as `buffer_u8` (`round(value * 128 + 128)`, at most 255). Its y goes down and its z away from you: for a splat at (x, y, z) in the game write x, -z, y. Fill a buffer and give it to `splat_load_buffer`. `sp_splat` in the demo's script `scr_sp_tests` does it.

## The rest

`splat_get_version()`, `splat_is_ready()` (always true, except for a moment in some browsers), `splat_last_error()`, `splat_last_error_code()`, `splat_get_cloud_count()` (to find forgotten ones), `splat_shutdown()` (runs by itself at the end of the game).

`SplatError`: `Ok` 0, `InvalidHandle` -1, `InvalidArgument` -2, `OutOfMemory` -3, `BufferTooSmall` -4, `InvalidData` -5, `DamagedData` -6, `NotPossible` -7, `Busy` -8, `TooLarge` -9.
