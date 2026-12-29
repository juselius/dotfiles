self: super:
let
  vmoptsName =
    "rider" + super.lib.optionalString super.stdenv.hostPlatform.is64bit "64" + ".vmoptions";

  rider-latest = super.unstable.rider.overrideAttrs (attrs: rec {
    version = "2026.3.2.1";
    name = "rider-${version}";

    src = super.fetchurl {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}.tar.gz";
      sha256 = "sha256-QNpj2YIcz45O/MEpkoxxvEc7jm+Om+nb7fjttdi6DzE=";
    };

    buildInputs = attrs.buildInputs ++ [
      super.kubelogin
    ];
  });
in
{
  inherit rider-latest;
}
