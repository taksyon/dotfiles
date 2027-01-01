# nix/pkgs/coredrill.nix
# Coding practice in the terminal (our own: github.com/taksyon/coredrill).
# To move to a newer commit: set rev, blank both hashes (lib.fakeHash),
# build, and copy in the hashes the two failures print.
# bubblewrap is the sandbox its tests run in and shellcheck gives advice on
# bash solutions; both go after PATH so ones already there win. cargo and
# bash come from the user's own environment.
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  bubblewrap,
  shellcheck,
}:

rustPlatform.buildRustPackage {
  pname = "coredrill";
  version = "0.1.0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "taksyon";
    repo = "coredrill";
    rev = "c80112dd05e5f6f16e1e6f0f79e285d8381ce85b";
    hash = "sha256-NwlCAX0EDbEJMUgxz8VvlxrLc+Ev30VAJo20v1CQ0CE=";
  };

  cargoHash = "sha256-1wY7ijNhdv2l7TB8A0/WrrG96f3tsgHOnF8Y7N+b5Ws=";

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/coredrill \
      --suffix PATH : ${
        lib.makeBinPath [
          bubblewrap
          shellcheck
        ]
      }
  '';

  meta = {
    description = "Coding practice in the terminal: Rust and bash problems with sandboxed tests";
    homepage = "https://github.com/taksyon/coredrill";
    license = lib.licenses.gpl3Plus;
    mainProgram = "coredrill";
    platforms = lib.platforms.linux;
  };
}
