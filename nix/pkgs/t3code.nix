# T3 Code nightly: the official AppImage from pingdotgg/t3code, wrapped for NixOS.
# To update: bump `version` and set `hash` to lib.fakeHash, then copy the hash from the build error.
{ appimageTools, fetchurl }:
let
  pname = "t3code-nightly";
  version = "0.1.19-nightly.20261226.6846";
  src = fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/T3-Code-Nightly-x86_64.AppImage";
    hash = "sha256-YkWeU/BVGzWbTlRZjy0NEDtNe0ZM6vkvOd2rmtGI2o4=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    install -m 444 -D ${contents}/t3code.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/t3code.desktop --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    cp -r ${contents}/usr/share/icons $out/share
  '';
}
