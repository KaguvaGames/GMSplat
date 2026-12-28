/// @desc The autotest's pictures. In a browser the test tool takes them: it waits for this line
if (show)
{
    if (page.view != undefined && frames mod 2 == 1) surface_save(application_surface, "show/" + string_replace_all(string_format(frames div 2, 4, 0), " ", "0") + ".png");
    exit;
}
if (shot == "") exit;
show_debug_message($"GSP: shot {shot} .");
if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmsplat_autotest_{shot}.png");
shot = "";
