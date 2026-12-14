# Criticality — Firefox theme

A static Firefox theme (`manifest.json` plus two SVGs) using the Criticality
palette from the VS Code theme: black panels, SCRAM red (`#ff474c`) accents,
hazard amber (`#ffb547`) hazard tape under the toolbar, and a faint radiation
trefoil with a Cherenkov glow at the right end of the toolbar.

The toolbar colour is half transparent so the images behind it show through.
Over the black frame it still comes out as near black.

## Try it (until Firefox restarts)

`about:debugging#/runtime/this-firefox` → **Load Temporary Add-on…** → pick
this folder's `manifest.json`. Click **Reload** there after editing a file.

## Install it for good

Release Firefox (the one in nixpkgs) only installs add-ons that Mozilla has
signed, themes included. Unlisted signing is free and automatic, and the theme
never appears on addons.mozilla.org:

1. Make API credentials at <https://addons.mozilla.org/developers/addon/api/key/>.
2. From this folder (bump `version` in `manifest.json` first if that version
   was signed before):

   ```bash
   nix shell nixpkgs#nodejs -c npx web-ext sign --channel=unlisted --ignore-files README.md --api-key "$AMO_JWT_ISSUER" --api-secret "$AMO_JWT_SECRET"
   ```

3. Move the signed file from `web-ext-artifacts/` to `criticality-theme.xpi`
   in this folder, then add to `ExtensionSettings` in
   `nix/nixos/desktop/firefox.nix`:

   ```nix
   "criticality-theme@taksyon" = {
     install_url = "file://${../../home/dylan/programs/firefox/theme/criticality-theme.xpi}";
     installation_mode = "force_installed";
   };
   ```

4. Rebuild, then enable it once in `about:addons` → Themes.
