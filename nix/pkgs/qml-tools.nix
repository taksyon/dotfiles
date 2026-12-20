# nix/pkgs/qml-tools.nix
# qtdeclarative's QML tools (qmlls, qmlformat, qmllint) with hover docs
# working in qmlls.
#
# qmlls reads the docs (qt-qml-docs.nix) through Qt Help, which it loads as
# a plugin from qttools at runtime. Without that plugin on QT_PLUGIN_PATH it
# returns empty hovers and says nothing, so qmlls is wrapped to find it
# rather than installing all of qttools.
#
# The wrapper also passes the docs as --doc-dir. That one is kept even when
# an editor adds its own: the VS Code Qt extension always appends -d with
# its kit's docs folder (missing on NixOS), and hovers still work. Point
# VS Code at this qmlls with
#   "qt-qml.qmlls.customExePath": "/etc/profiles/per-user/<user>/bin/qmlls"
{
  symlinkJoin,
  makeWrapper,
  kdePackages,
  qt-qml-docs,
}:

symlinkJoin {
  name = "qml-tools-${kdePackages.qtdeclarative.version}";
  paths = [
    kdePackages.qtdeclarative
    qt-qml-docs
  ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/qmlls \
      --prefix QT_PLUGIN_PATH : ${kdePackages.qttools}/lib/qt-6/plugins \
      --add-flags "--doc-dir $out/share/qt-qml-docs"
  '';
}
