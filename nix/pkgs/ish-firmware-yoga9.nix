# nix/pkgs/ish-firmware-yoga9.nix
# Intel Integrated Sensor Hub firmware for the Lenovo Yoga 9 2-in-1 14ILL10
# (83LC): the accelerometers behind auto-rotate. linux-firmware has only the
# generic Lunar Lake image and a few ThinkPad ones, and this board refuses
# the generic one ("ISH loader: cmd 2 failed 10"), so the image comes out of
# Lenovo's Windows driver, fetched at build time and not kept in the repo.
#
# The kernel asks for ish_lnlm_<crc32 of DMI sys_vendor>_<crc32 of
# product_name>.bin before the generic file: LENOVO is 53c4ffad and 83LC is
# 81ef44b8. Used by hosts/yoga9i/hardware.nix.
{
  lib,
  stdenvNoCC,
  fetchurl,
  innoextract,
}:

stdenvNoCC.mkDerivation {
  pname = "ish-firmware-yoga9-14ill10";
  version = "5.8.0.7727";

  src = fetchurl {
    url = "https://download.lenovo.com/consumer/mobiles/zzyo037fue80ujh0.exe";
    hash = "sha256-y90DzBwe4+B7m8Bs40W21cLKXWAWnAJlLRTxtifBBJ4=";
  };

  nativeBuildInputs = [ innoextract ];
  dontUnpack = true;

  # The image the Windows driver is told to load (FwImageName in
  # IshHeciExtensionTemplate.inf), Lenovo's build; the other .bin in the
  # package is Intel's generic one
  installPhase = ''
    runHook preInstall
    innoextract -s -d x $src
    image=$(find x -name ishS_MEU_aligned.bin)
    install -Dm444 "$image" $out/lib/firmware/intel/ish/ish_lnlm_53c4ffad_81ef44b8.bin
    runHook postInstall
  '';

  meta = {
    description = "Intel ISH firmware for the Lenovo Yoga 9 2-in-1 14ILL10, from Lenovo's driver package";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.linux;
  };
}
