# nix/pkgs/qt-qml-docs.nix
# Qt's QML documentation as .qch files, for qmlls's hover docs (see
# qml-tools.nix). nixpkgs doesn't build the module docs (kdePackages.qtdoc
# only has the overview pages), so these are Qt's own prebuilt docs from
# its online installer repository, the same archives `aqt install-doc` uses.
#
# Only the .qch files are kept. To update for a new Qt release, read the
# `qt.qt6.<ver>.doc` entry in
#   https://download.qt.io/online/qtsdkrepository/all_os/qt/qt6_<ver>_unix_line_endings_src/Updates.xml
# for the new build id, then take each hash from the archive's .sha256 file
# (`nix hash convert --hash-algo sha256 --to sri <hex>`).
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "6.12.0";
  build = "${version}-0-202609280346";
  base = "https://download.qt.io/online/qtsdkrepository/all_os/qt/qt6_${
    lib.replaceStrings [ "." ] [ "" ] version
  }_unix_line_endings_src/qt.qt6.${lib.replaceStrings [ "." ] [ "" ] version}.doc";

  # The modules whose types show up in QML (QtQuick.Layouts is in qtquick).
  modules = {
    qtlabsplatform = "sha256-1X45o4C930lxSS52JvsHD5LDqYPXmYzbh9KtbuJmsQ4=";
    qtqml = "sha256-58qrUgpoFlmDzM6HRAxzEYj/Td+Jwxi8HaZNMNXvz1I=";
    qtqmlcore = "sha256-loa99chX8HrVa6ZbcsPP7EXw0SJ39l8LvyWIgqNZCTM=";
    qtqmlmodels = "sha256-6EjrJjuoIadMve/Ma0hJ3Pkb4UVZ4EyZ1DYEH33XJZI=";
    qtqmlworkerscript = "sha256-f3mGrsc6HXmO6aV+fdaQHd7ELmRk6jV4IB+FBrpaovU=";
    qtqmlxmllistmodel = "sha256-H21eLlP4MoQ+HIgmwdJOd2lZqyQdM5KstT7r0C8cAUI=";
    qtquick = "sha256-V95D8X8oiVD7IplXr/FBoKFNpgGh3gLVnzjGn1g6CKk=";
    qtquickcontrols = "sha256-4OehMCMgLmMKfi2MT3JYS4KSw+DHPzRwPwXuBR5gaCU=";
    qtquickdialogs = "sha256-gq1D0ei4+eeD91VfwoPMzG80auGgu/w3YBy4ikUb1Hk=";
  };

  archives = lib.mapAttrsToList (
    name: hash:
    fetchurl {
      url = "${base}/${build}${name}-documentation.tar.xz";
      inherit hash;
    }
  ) modules;
in
stdenvNoCC.mkDerivation {
  pname = "qt-qml-docs";
  inherit version;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/qt-qml-docs
    for a in ${lib.concatStringsSep " " archives}; do
      tar -xJf "$a" -C $out/share/qt-qml-docs --wildcards '*.qch'
    done
    runHook postInstall
  '';

  meta = {
    description = "Qt ${version} QML module documentation (.qch) for qmlls";
    license = lib.licenses.fdl13Only;
  };
}
