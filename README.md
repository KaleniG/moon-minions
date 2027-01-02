<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Moon Minions</h1>

*Moon Minions* (2004) by Scott Cawthon is an online role-playing game about small robots. Its server
is gone; this starts one on your own PC, so that you can play it alone. This runs the Windows
version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Moon Minions.7z`. It is not in the git repository; the zip version of this project
has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Moon Minions.exe` | `294eae50ed7710bfc32b088994b86eece2e25363aa58da5026f3687558806614` |
| `cncs232.dll` | `4448cb76a65999e8122fbd1a430c1ee77d9949985be95bc37e11b26752951921` |
| `server.exe` | `a7e2c34b6a4154e37f880de13e77071567e58229e97319eae32f3fa52685bac0` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/moon-minions -- install ~/Downloads/"Moon Minions.7z"
nix run github:KaleniG/moon-minions
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.moon-minions = {
  url = "github:KaleniG/moon-minions";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.moon-minions.nixosModules.default ];
programs.moon-minions.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.moon-minions.homeManagerModules.default ];
programs.moon-minions.enable = true;
```

Rebuild, then install the game itself once:

```sh
moon-minions install ~/Downloads/"Moon Minions.7z"
```

After that, *Moon Minions* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.moon-minions = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/MoonMinions"
                      # null: ~/.local/share/moon-minions
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.moon-minions`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland gcc-mingw-w64-i686 libxext-dev libxrandr-dev zenity iproute2 fluidsynth fluid-soundfont-gm
```

Then, in the folder with this README:

```sh
./moon-minions install    # with the file or a folder behind it, if it is somewhere else
./moon-minions menu       # adds it to your app menu
./moon-minions            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland mingw32-gcc libXext-devel libXrandr-devel zenity iproute fluidsynth fluid-soundfont-gm
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland mingw-w64-gcc libxext libxrandr zenity iproute2 fluidsynth soundfont-fluid
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `i686-w64-mingw32-gcc`, `ip`
(iproute2), `fluidsynth` with a sound font. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Moon Minions.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

Click the field to change your name, then click *Start*. The mouse in menus, arrow keys to walk.
Escape or Alt + F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `moon-minions play` or `moon-minions window`. The game's picture
has 520x340 points, and the window shows it at twice that size; for another size, put it behind, for
example `moon-minions window 780x510`. The window needs a desktop with Wayland.

All commands:

```
moon-minions                  start the game; asks whether to use full screen or a window
moon-minions play             start it in full screen
moon-minions window [SIZE]    start it in a window, 1040x680 if you don't say how large
moon-minions                  play alone, with a server of its own
moon-minions install [FILE]   set everything up
moon-minions menu             add the game to the app menu (not needed on NixOS)
moon-minions status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/moon-minions`; to keep it somewhere else, set
`MOONMINIONS_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything, delete
that folder and, if you used `menu`, also `~/.local/share/applications/moon-minions.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/moon-minions.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The server.** The game was made to be played over the internet, and its server is long gone. But
the program of the server came with the game. So the script starts both in a network of their own
(`unshare`), in which your PC has the addresses where the game looks for the server. Nothing leaves
your PC, and there are no other players. Some systems don't allow such networks for everybody, for
example Ubuntu since 24.04; there, the game starts without a server.

**Fields and lists.** The name, the chat and the lists are ordinary fields of Windows, and Wine
draws the picture of the game above them: you would not see them. `controls/controls.c`, a small
Windows program, looks where they are, and `controls/holes.c` cuts holes into the picture there.
That only works in an X server with the shape of the picture. So on a desktop with Wayland, the game
gets one of its own (`Xwayland`) also in full screen, just as large as the picture, and the desktop
enlarges all of it. `fit.c` sees to it that it keeps its shape. For a larger window, `frame.c` tells
`Xwayland` to have it enlarged, too.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**The music.** It is MIDI: only notes, no sound. Windows has a synthesizer that plays them, Wine
doesn't. So the script starts [FluidSynth](https://www.fluidsynth.org) together with the game. The
instruments come from a sound font: with Nix, that is [GeneralUser
GS](https://schristiancollins.com/generaluser.php), elsewhere the one of your system, so the music
may sound a bit different there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/moon-minions/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- GeneralUser GS, which only the Nix package uses: © S. Christian Collins, under
  [its own free license](https://github.com/mrbumpy409/GeneralUser-GS/blob/main/documentation/LICENSE.txt).

`./make-zip "Moon Minions.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
