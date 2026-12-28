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
var _cards = [["scan", "The cactus", "Made from 427 photos: every spine is there. Fly around it,\nand throw marbles that bounce on it"], ["tests", "Self-test", "Every function, wrong input, damaged files, and pictures"]];
var _go = "";
for (var _i = 0; _i < 2; _i++)
{
    var _x = 240, _y = 220 + _i * 190, _over = demo_mouse_in(_x, _y, 800, 160);
    demo_round(_x, _y, 800, 160, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 26, 8, 108, _i == 0 ? DEMO_HOT : DEMO_COOL, 6);
    demo_text(_x + 34, _y + 18, _cards[_i][1], c_white, 38);
    demo_text(_x + 34, _y + 74, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = splat_is_ready();
demo_text(DEMO_W / 2, 650, _ready ? $"{splat_get_version()}. Scan: 3D SCAN STUDIO iris (CC0)" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
