/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
page_w = 0;
page_h = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMSPLAT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends.
var _desktop = os_browser == browser_not_a_browser;
// A film: GMSPLAT_SHOW=cubes, slices, flight, dance, fur, scan, spines, marbles or wave. 60 pictures for each second in the folder splat_show.
// GMSPLAT_SECONDS: how long. GMSPLAT_STILLS="1,2.5": only the pictures at these seconds. GMSPLAT_RAW=1: bare pixels (RGBA) instead of .png
show_name = _desktop ? environment_get_variable("GMSPLAT_SHOW") : "";
show = show_name != "";
show_seconds = 10;
show_from = 0;
stills = [];
film_small = -1;
if (show)
{
    if (environment_get_variable("GMSPLAT_SECONDS") != "") show_seconds = real(environment_get_variable("GMSPLAT_SECONDS"));
    var _list = environment_get_variable("GMSPLAT_STILLS");
    if (_list != "") stills = string_split(_list, ",");
    for (var _i = 0; _i < array_length(stills); _i++) stills[_i] = round(real(stills[_i]) * 60);
    if (array_length(stills) > 0) show_seconds = stills[array_length(stills) - 1] / 60;
}
autotest = DEMO_AUTOTEST || (_desktop && environment_get_variable("GMSPLAT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
}
order = ["tests", "scan", "cubes", "flight", "dance", "fur", "menu"];
turn = -1;
frames = 0;
shot = "";

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "scan": page = new DemoScanPage(show); break;
        case "wave":
        case "spines":
        case "marbles": page = new DemoScanPage(1, _name); break;
        case "cubes": page = new DemoCutPage(false, show); break;
        case "slices": page = new DemoCutPage(true, show); break;
        case "flight": page = new DemoFlightPage(show); break;
        case "dance": page = new DemoDancePage(show); break;
        case "fur": page = new DemoFurPage(show); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GSP: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmsplat_autotest_log.txt");
        if (variable_global_exists("sp_state")) for (var _i = 0; _i < array_length(global.sp_state.lines); _i++) file_text_write_string(_f, global.sp_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
global.sp_scan = -2;
if (show)
{
    // twice as large as the film, for smooth edges
    surface_resize(application_surface, 3840, 2160);
    open_page(show_name);
}
else if (!autotest) open_page("menu");
