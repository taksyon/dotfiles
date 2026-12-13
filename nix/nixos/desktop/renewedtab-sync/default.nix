{ ... }:

# Two-way sync of the Renewed Tab new-tab extension's state with
# ~/.dotfiles/backups/renewedtab/renewedtab.json, which git carries between
# machines (Firefox Sync doesn't carry extension storage.local). How it
# behaves: see renewedtab-sync.sys.mjs.
#
# Firefox runs the autoconfig file (mozilla.cfg) with chrome privileges at
# startup. This loader serves the module's directory at
# resource://renewedtab-sync/ and imports it from there.
let
  dir = ./.;
in
{
  programs.firefox.autoConfig = ''
    // renewedtab-sync (nix/nixos/desktop/renewedtab-sync)
    try {
      Components.classes["@mozilla.org/network/protocol;1?name=resource"]
        .getService(Components.interfaces.nsIResProtocolHandler)
        .setSubstitution(
          "renewedtab-sync",
          Components.classes["@mozilla.org/network/io-service;1"]
            .getService(Components.interfaces.nsIIOService)
            .newURI("file://${dir}/")
        );
      ChromeUtils.importESModule("resource://renewedtab-sync/renewedtab-sync.sys.mjs");
    } catch (e) {
      Components.utils.reportError(e);
    }
  '';
}
