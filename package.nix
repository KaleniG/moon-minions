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
, bash
, iproute2
  # Where the game is kept, e.g. "$HOME/Games/MoonMinions".
  # null: ~/.local/share/moon-minions
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "MOONMINIONS_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland bash iproute2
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
    fileset = lib.fileset.unions [ ./moon-minions ./icon.png ./bars.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "moon-minions";
      desktopName = "Moon Minions";
      comment = "Small robots on a green moon";
      exec = "moon-minions";
      icon = "moon-minions";
      categories = [ "Game" ];
      startupWMClass = "moon minions.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 moon-minions $out/bin/moon-minions
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/moon-minions.png
    install -Dm755 bars $out/libexec/moon-minions/bars
    install -Dm755 cover $out/libexec/moon-minions/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/moon-minions ${lib.escapeShellArgs wrapperArgs} --set MOONMINIONS_BARS $out/libexec/moon-minions/bars --set MOONMINIONS_COVER $out/libexec/moon-minions/cover
  '';

  meta = {
    description = "Setup and launcher for Moon Minions (2004) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/moon-minions";
    license = lib.licenses.mit;
    mainProgram = "moon-minions";
    platforms = [ "x86_64-linux" ];
  };
}
