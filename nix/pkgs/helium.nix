# Helium browser (not in nixpkgs): the official AppImage from imputnet/helium-linux, wrapped for NixOS.
# To update: bump `version` and set `hash` to lib.fakeHash, then copy the hash from the build error.
{ appimageTools, fetchurl }:
let
  pname = "helium";
  version = "0.23.4.1";
  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${version}/${pname}-${version}-x86_64.AppImage";
    hash = "sha256-6ZR36v3U5pecXNxpZRzKapBGi9h7g8PgeKO6KVoDaZs=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    install -m 444 -D ${contents}/${pname}.desktop -t $out/share/applications
    cp -r ${contents}/usr/share/icons $out/share
  '';
}
