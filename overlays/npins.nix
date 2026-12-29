self: super:
let
  sources = import ../npins;
  unstable = import sources.unstable {
    inherit (super.stdenv.hostPlatform) system;
    config.allowUnfree = true;
    overlays = [
      (import "${sources.obx-pkgs}/overlay.nix")
    ];
  };
  # inherit (import sources.claude-vm { }) claude-vm;
in
{
  inherit unstable;
  npins = sources;
}
