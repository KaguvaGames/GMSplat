/// @desc The page's 3D part
draw_clear(DEMO_BACK);
if (show && array_length(stills) > 0 && !array_contains(stills, frames)) exit; // only the pictures that were asked for
if (page != undefined && splat_is_ready()) page.scene();
