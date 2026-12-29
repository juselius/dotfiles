self: super:
let
  rpath =
    with super;
    super.lib.makeLibraryPath [
      stdenv.cc.cc.lib
      zlib
    ];

  vmoptsName =
    "rider" + super.lib.optionalString super.stdenv.hostPlatform.is64bit "64" + ".vmoptions";

  jetbrains-libdbm = super.callPackage ./pkgs/jetbrains-libdbm/package.nix { };

  clion = super.callPackage ./pkgs/clion/package.nix {
    inherit jetbrains jetbrains-libdbm;
  };

  rider = super.callPackage ./pkgs/rider/package.nix {
    inherit jetbrains jetbrains-libdbm;
  };

  jetbrains =
    super.callPackage ./pkgs/jetbrains {
      inherit rider clion;
      inherit (super.jetbrains)
        datagrip
        dataspell
        goland
        intellij-idea
        intellij-idea-oss
        jetbrains-gateway
        jetbrains-mps
        phpstorm
        pycharm
        pycharm-oss
        ruby-mine
        rust-rover
        webstorm
        ;
    }
    // {
      jdk-no-jcef = super.jetbrains.jdk-no-jcef;
    };

  rider-latest = super.unstable.jetbrains.rider.overrideAttrs (attrs: rec {
    version = "2026.3.2";
    name = "rider-${version}";

    src = super.fetchurl {
      url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}.tar.gz";
      sha256 = "sha256-VJ5iE9NoJUp+HYc017wg6ufuBSqJj1OiV+DGDuuJvK8=";
    };

    # buildInputs = attrs.buildInputs ++ [
    #   super.kubelogin
    #   super.libGL
    # ];
  });
in
{
  rider-latest = jetbrains.rider;
  # inherit rider-latest;
  # rider-stable = rider-latest;
}
