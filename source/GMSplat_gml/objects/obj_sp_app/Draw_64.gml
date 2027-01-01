/// @desc Texts and buttons
if (show) exit;
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMSplat", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 124, "Real things, scanned with a camera, in GameMaker", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["scan", "The cactus", "Made from 427 photos: every spine is there.\nFly around it and throw marbles at it"],
    ["flight", "Among giants", "A small plane flies between scans\nten metres high, in a desert at sunset"],
    ["fur", "Fur", "Splats made in code: a furry creature\nmeets the cactus"],
    ["cubes", "Cut to pieces", "The scan is cut into cubes or slices\nthat fly apart and come back"],
    ["dance", "Dancers", "One scan, drawn many times,\nhopping to the beat"],
    ["tests", "Self-test", "Every function, wrong input,\ndamaged files, and pictures"]
];
var _go = "";
for (var _i = 0; _i < 6; _i++)
{
    var _x = 60 + (_i mod 2) * 590, _y = 184 + (_i div 2) * 152, _over = demo_mouse_in(_x, _y, 570, 138);
    demo_round(_x, _y, 570, 138, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 94, _i == 5 ? DEMO_COOL : DEMO_HOT, 6);
    demo_text(_x + 30, _y + 12, _cards[_i][1], c_white, 34);
    demo_text(_x + 30, _y + 62, _cards[_i][2], DEMO_SOFT, 22);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = splat_is_ready();
demo_text(DEMO_W / 2, 650, _ready ? $"{splat_get_version()}. Scan: 3D SCAN STUDIO iris (CC0)" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
