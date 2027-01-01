/// @desc The autotest's pictures. In a browser the test tool takes them: it waits for this line
if (show)
{
    if (frames == 0 || (array_length(stills) > 0 && !array_contains(stills, frames))) exit;
    if (!surface_exists(film_small)) film_small = surface_create(1920, 1080);
    surface_set_target(film_small);
    draw_clear_alpha(c_black, 1);
    gpu_set_blendenable(false);
    gpu_set_texfilter(true);
    gpu_set_colorwriteenable(true, true, true, false);
    draw_surface_stretched(application_surface, 0, 0, 1920, 1080);
    gpu_set_colorwriteenable(true, true, true, true);
    gpu_set_texfilter(false);
    gpu_set_blendenable(true);
    surface_reset_target();
    var _file = $"splat_show/{show_name}_" + string_replace_all(string_format(frames, 4, 0), " ", "0");
    if (environment_get_variable("GMSPLAT_RAW") != "1") surface_save(film_small, _file + ".png");
    else // the bare pixels: several times faster
    {
        var _raw = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
        buffer_get_surface(_raw, film_small, 0);
        buffer_save(_raw, _file + ".raw");
        buffer_delete(_raw);
    }
    exit;
}
if (shot == "") exit;
show_debug_message($"GSP: shot {shot} .");
if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmsplat_autotest_{shot}.png");
shot = "";
