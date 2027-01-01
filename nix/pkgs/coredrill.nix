# nix/pkgs/coredrill.nix
# Coding practice, our own (github.com/taksyon/coredrill): `coredrill` in the
# terminal and `coredrill-gui`, its window (egui), with a desktop entry.
# To move to a newer commit: set rev, blank both hashes (lib.fakeHash),
# build, and copy in the hashes the two failures print.
# bubblewrap is the sandbox its tests run in and shellcheck gives advice on
# bash solutions; both go after PATH so ones already there win. cargo and
# bash come from the user's own environment.
# The window loads Wayland/X11, xkbcommon, OpenGL and fontconfig at run time
# (winit and glutin dlopen them), so it is wrapped with where they are.
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  bubblewrap,
  shellcheck,
  fontconfig,
  libGL,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxcb,
}:

let
  tools = lib.makeBinPath [
    bubblewrap
    shellcheck
  ];
in
rustPlatform.buildRustPackage {
  pname = "coredrill";
  version = "0.1.0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "taksyon";
    repo = "coredrill";
    rev = "1113a07875fe69d1d742bd714d925dfab035da59";
    hash = "sha256-ZgRUbzqGeoQhwBTbMOquGoVJnkcEweSrOPiK4UoGf7w=";
  };

  cargoHash = "sha256-z+qxsSZFvhga4ej7w0+OQ+UIB7/a50DVVILv4QXALGQ=";

  # the terminal program and the window
  cargoBuildFlags = [ "--workspace" ];
  cargoTestFlags = [ "--workspace" ];

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [ fontconfig ];

  postInstall = ''
    wrapProgram $out/bin/coredrill --suffix PATH : ${tools}
    wrapProgram $out/bin/coredrill-gui \
      --suffix PATH : ${tools} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          fontconfig
          libGL
          libxkbcommon
          wayland
          libx11
          libxcursor
          libxi
          libxcb
        ]
      }
    install -Dm644 gui/assets/coredrill.desktop $out/share/applications/coredrill.desktop
    install -Dm644 gui/assets/coredrill.svg $out/share/icons/hicolor/scalable/apps/coredrill.svg
  '';

  meta = {
    description = "Coding practice on your own machine: Rust and bash problems with sandboxed tests";
    homepage = "https://github.com/taksyon/coredrill";
    license = lib.licenses.gpl3Plus;
    mainProgram = "coredrill";
    platforms = lib.platforms.linux;
  };
}
