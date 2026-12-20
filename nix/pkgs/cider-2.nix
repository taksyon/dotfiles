# nix/pkgs/cider-2.nix
{ appimageTools, requireFile }:
let
  pname = "cider-2";
  version = "4.0.17";
  src = requireFile {
    name = "cider-v4.0.17-linux-x64.AppImage";
    url = "https://cider.sh";
    sha256 = "14dbvfv79ww0jn3g37745rb0xds3axazml03f0ldpbxf5a4kkc9z";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    # syntax: bash
    # The AppImage's desktop file runs `Cider` and asks for icon `cider`, but
    # the wrapper is bin/cider-2 and the icon file is Cider.png (icon names
    # are case-sensitive)
    install -Dm444 ${contents}/Cider.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/Cider.desktop \
      --replace-fail 'Exec=Cider' 'Exec=cider-2' \
      --replace-fail 'Icon=cider' 'Icon=Cider'
    cp -r ${contents}/usr/share/icons $out/share
  '';
}
