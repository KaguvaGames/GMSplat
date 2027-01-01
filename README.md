# GMSplat

Real things and places in GameMaker, as real as in the photos: it draws **Gaussian splats**, scans made of hundreds of thousands of soft spots of colour. Every function starts with `splat_`.

![A real cactus in GameMaker, with marbles that bounce on it](docs/pictures/cactus.jpg)

- **Opens the usual files:** `.ply` from training programs, SuperSplat's compressed `.ply`, `.splat` and Niantic's `.spz`.
- **Fast:** 1.28 million splats at 60 frames a second on a Mac mini M1. It sorts them on its own thread.
- **Mixes with your 3D:** your models hide behind a scan and in it, down to single spines.
- **Solid when you want it:** `splat_cloud_raycast` finds the surface, so things can stand, bounce and be clicked on it.
- **Edits scans in the game:** crop, move, turn, scale, join, thin out for phones, and save.
- **Appears in style:** a wave that builds the scan out of bright dots, size and tint.

```gml
// Create
cloud = splat_load("cactus.spz");
view = new SplatView(cloud);

// Draw, with your 3D camera set, after your solid models
view.draw();

// Clean Up
view.destroy();
splat_cloud_destroy(cloud);
```

[The guide](docs/GUIDE.md) explains every function. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## Where scans come from

- **Your own photos or video:** programs such as Postshot, Nerfstudio, Polycam, Scaniverse or Luma make them. Save as `.ply` or `.spz`.
- **Clean them first:** [SuperSplat](https://superspl.at/editor) is free and runs in the browser. Cut away the floating bits around the thing.
- **Look at the licence** of a scan that you download. Many are only for non-commercial use.

## When to use it

**A good choice for:**

- One or a few real things that must look real: a museum, a product, a boss made of clay, a room for an escape game.
- Hair, spines, leaves, glass and smoke, which models of triangles do badly.
- Backgrounds with real depth, instead of a flat photo.

**Better with something else:**

- Things that bend or walk: a scan is stiff. Models with bones do that.
- Things that need light that changes: the light of the photos is baked into the colours.
- Small games for the web: even a small scan is about 2 MB.

## Speed

The demo's cactus table at 1280 x 720. Milliseconds from one picture to the next, the middle value. 16.7 is 60 a second, the most that these screens show.

| | Splats | Middle | Slowest of 20 |
|---|---:|---:|---:|
| Mac mini, Apple M1 | 1,280,530 | 16.7 to 19.1 | 18.2 to 23.5 |
| Windows PC, Intel HD 630 (built into a processor of 2017) | 1,280,530 | 81.7 | 299 |
| Edge on that PC | 108,380 | 17 | 25 |
| Android emulator on the Mac mini | 108,380 | 17.5 | 56.2 |

What the C++ part needs on the Mac mini for 695,779 splats: reading the compressed `.ply` 13 ms, one sort 4.3 ms on its own thread, a ray 0.09 ms (the first after a change 145 ms), saving as `.spz` 226 ms.

The graphics card does most of the work, and large splats near the camera cost most. For phones, browsers and small graphics chips use `splat_cloud_reduce` or a smaller scan. No dedicated graphics card and no real phone was measured yet.

### Size of files

| The cactus | 695,779 splats | 139,410 splats |
|---|---:|---:|
| SuperSplat's compressed `.ply` | 42.6 MB | 8.5 MB |
| The same as `.spz`, saved by GMSplat | 9.8 MB | 2.1 MB |

## Results of the tests

The demo tests itself: every function, wrong input, damaged files, loading in the background, and the colours of drawn pixels compared with the formula. Windows, Linux and HTML5 ran again on 2027-01-01, with the newest pages.

| Platform | Checks passed | Failed | Where |
|---|---:|---:|---|
| Windows x64 | 124 | 0 | a real PC |
| macOS arm64 | 124 | 0 | a real Mac |
| Linux x64 | 124 | 0 | Ubuntu in a virtual machine |
| Android arm64 | 124 | 0 | the emulator |
| iOS | 124 | 0 | the simulator |
| HTML5 | 113 | 0 | Edge, with and without a graphics card. Browsers can't save `.spz`: 11 checks less |

- **The C++ alone:** 32 checks on macOS, with 1,400 damaged files, also with the address and undefined behaviour sanitizers.

**Never tried:** real phones, an Intel Mac, 32-bit and x86 Android, Firefox, Safari and Chrome, dedicated graphics cards, and games compiled with YYC.

## Install

Copy these into your project: the extensions `GMSplat` and `ExtensionCore`, the scripts `GMSplat_API`, `GMSplat_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`, and the shader `shd_splat`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.57 MB |
| macOS | 1.7 MB |
| Linux | 1.0 MB |
| Android, for each kind of processor | 1.1 to 1.5 MB |
| HTML5 | 0.12 MB, 0.08 MB as it is sent (gzip) |

## Limits

- **Colours are the same from all sides.** Files can hold colours that change with the angle (spherical harmonics). They are left out.
- **Splats of different clouds** are not sorted with each other: views are drawn one after the other. Join clouds that stand in each other with `splat_cloud_append`.
- **Splats don't hide solid things drawn later:** draw your solid models first, then the scan.
- **Glass and particles** in a scan are drawn before or after all of it.
- **At most** 13 million splats on computers and 3.3 million on phones and in browsers, if the memory allows it.
- **When the camera turns fast**, the order is one or a few pictures late. `view.wait = true` waits for it.
- **Two cameras** (split screen): one `SplatView` for each.
- Browsers sort in the game's own thread, and `splat_load_async` stops the game for a moment there.
- Not read: `.ksplat`, `.sog`, `.lcc`, and `.ply` files with text instead of numbers.

## Other extensions

We found no GameMaker extension that draws Gaussian splats, in web searches of December 2026. One may exist.

## Demo

[source/GMSplat_gml/GMSplat.yyp](source/GMSplat_gml/GMSplat.yyp): a real cactus, made from 427 photos, and marbles that bounce on it. More pages: a plane that flies between cacti ten metres high, the scan cut into cubes and slices, many dancers made of one scan, and a furry creature whose fur is splats made in code.

| | |
|---|---|
| ![It appears in a wave of light](docs/pictures/wave.jpg) | ![Close to the spines](docs/pictures/spines.jpg) |

The scan is by [3D SCAN STUDIO iris](https://www.steam-studio.jp) (steam studio), CC0. [More about it](https://note.com/steam_studio/n/ne9736d94f162).

## Support

GMSplat is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE). Zstandard is used under its BSD licence: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Its authors have nothing to do with GMSplat and don't recommend it.
