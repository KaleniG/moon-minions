{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
, libxext
, pkgsCross
, bash
, iproute2
  # Where the game is kept, e.g. "$HOME/Games/MoonMinions".
  # null: ~/.local/share/moon-minions
, gameFolder ? null
}:

let
  # A small Windows program that looks where the fields and lists of the game are
  controls = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "moon-minions-controls";
    src = ./controls;
    buildPhase = "$CC -O2 -Wall -Wextra -static -o controls.exe controls.c";
    installPhase = "install -Dm644 -t $out controls.exe";
  };

  wrapperArgs = [
    "--set" "MOONMINIONS_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity bash iproute2 fluidsynth
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export MOONMINIONS_DIR="''${MOONMINIONS_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "moon-minions";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./moon-minions ./icon.png ./bars.c ./frame.c ./cover.c ./fit.c ./controls ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxext libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -shared -fPIC -o fit.so fit.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    $CC -O2 -Wall -Wextra -o holes controls/holes.c -lX11 -lXext
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "moon-minions";
      desktopName = "Moon Minions";
      comment = "Small robots on a green moon";
      exec = "moon-minions choose";
      icon = "moon-minions";
      categories = [ "Game" ];
      startupWMClass = "moon minions.exe";
      actions.full = { name = "Play in Full Screen"; exec = "moon-minions play"; };
      actions.window = { name = "Play in a Small Window"; exec = "moon-minions window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 moon-minions $out/bin/moon-minions
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/moon-minions.png
    install -Dm755 bars $out/libexec/moon-minions/bars
    install -Dm755 frame.so $out/libexec/moon-minions/frame.so
    install -Dm755 fit.so $out/libexec/moon-minions/fit.so
    install -Dm755 cover $out/libexec/moon-minions/cover
    install -Dm755 holes $out/libexec/moon-minions/holes
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/moon-minions ${lib.escapeShellArgs wrapperArgs} --set MOONMINIONS_BARS $out/libexec/moon-minions/bars --set MOONMINIONS_FRAME $out/libexec/moon-minions/frame.so --set MOONMINIONS_FIT $out/libexec/moon-minions/fit.so --set MOONMINIONS_COVER $out/libexec/moon-minions/cover --set MOONMINIONS_CONTROLS ${controls}/controls.exe --set MOONMINIONS_HOLES $out/libexec/moon-minions/holes --set MOONMINIONS_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for Moon Minions (2004) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/moon-minions";
    license = lib.licenses.mit;
    mainProgram = "moon-minions";
    platforms = [ "x86_64-linux" ];
  };
}
