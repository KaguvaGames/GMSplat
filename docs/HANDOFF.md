# GMSplat: notes for developers

## How it works

- `source/spec.gmidl` is the list of functions; extgen makes `code_gen/` and `GMSplat_API` from it (`tools/mac/extgen.sh`). Never edit those by hand.
- `src/core/cloud.cpp`: changes, measures, rays, the order, the texture. `files.cpp`: readers and writers. No GameMaker in there: `tests/run.sh` tests it alone.
- `src/native/GMSplat_native.cpp`: handles, two threads (one loads, one sorts), the functions of the spec.
- `GMSplat_Tools`: loading, saving and `SplatView`. `shd_splat`: the drawing.

**Drawing.** GameMaker has no instancing and no compute shaders. So one frozen vertex buffer holds 65,536 triangles that know only their number. The vertex shader looks up, in a texture, which splat has that place in the order, and in a second texture the splat itself: 5 pixels of 8-bit RGBA (x, y, z with 24 bits each, with a size beside each, the turn, the colour). It works out the ellipse on the screen and puts the triangle around it. After each sort only the order texture (4 bytes for each splat) is sent again.

**Direct3D.** GameMaker gives textures only to the pixel shader: a vertex shader reads zeros. `__splat_share_textures` takes the context from `os_get_info()[? "video_d3d11_context"]` and copies the pixel shader's textures to the vertex shader. GameMaker sets them when it draws, so `SplatView` first draws one triangle of nothing (`u_scale.z` = 0). OpenGL and WebGL need none of that.

**Axes.** Files are turned to z up while reading: `.ply` and `.splat` have y down and z forward, `.spz` y up and z back.

## Building and testing

| | |
|---|---|
| Windows | `tools/windows/sp_all.sh` (copies to the Windows PC, builds, runs the self-test there) |
| macOS | `tools/mac/sync_to_mac.sh`, then on the Mac `tools/mac/sp_run_mac.sh` |
| Linux | `tools/linux/sync.sh`, then on the machine `tools/linux/sp_build.sh` |
| Android | `tools/windows/sp_android.ps1`, `sp_apk.ps1 -Autotest` |
| iOS | on the Mac `AUTOTEST=1 tools/mac/sp_ios_build.sh`, `sp_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, `tools/web/run_web.sh` |
| The C++ alone | `tests/run.sh [files to read]`, `SAN=1` with sanitizers |

`tools/gen_demo_yy.py` writes the demo's resource files. `sp_show.ps1` and `sp_show_mac.sh` make the pictures of a scene (`GMSPLAT_SHOW=cubes`, `slices`, `flight`, `dance`, `fur`, `scan`, `spines`, `marbles` or `wave`; `GMSPLAT_SECONDS`, `GMSPLAT_STILLS`), or of the scan from each place in `GMSPLAT_LOOK="x,y,z,yaw,pitch;..."`. The scenes are in `scr_sp_cut`, `scr_sp_flight`, `scr_sp_dance` and `scr_sp_fur`; `scr_sp_stage` has their camera, shadows, mirror floor and glow. The films use more splats and scans than the live pages; `demo_light()` says where the pages use fewest (phones, browsers, Intel graphics). Each `SplatView` sorts and sends its order again when it or the camera moves, so many of them cost more than many splats.

## Traps

- `static x = ...` lines run before the rest of a function: a `static` with `vertex_format_end()` fails.
- A full disk on the Mac freezes the sort thread (no swap): it looks like a deadlock, `df -h` tells.
- `.splat` keeps turns in 8 bits: about 0.4 degrees off.
