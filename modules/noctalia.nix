{
  pkgs,
  config,
  lib,
  ...
}:
with lib;
let
  cfg = config.dotfiles.desktop;
  sources = import ../npins;
  noctalia-package = pkgs.callPackage "${sources.noctalia-shell}/nix/package.nix" { };
  noctalia-shell = {
    home.packages = with pkgs; [
      grim
      slurp
      wl-clipboard
      tesseract
      imagemagick
      zbar
      translate-shell
      wf-recorder
      ffmpeg
      gifski
      satty
    ];
    programs.noctalia.systemd.enable = false;
    programs.noctalia = {
      enable = true;
      package = noctalia-package;
      # settings = {
      #   # configure noctalia here
      #   bar = {
      #     # density = "compact";
      #     # position = "right";
      #     showCapsule = false;
      #     widgets = {
      #       left = [
      #         {
      #           id = "ControlCenter";
      #           useDistroLogo = true;
      #         }
      #         {
      #           id = "WiFi";
      #         }
      #         {
      #           id = "Bluetooth";
      #         }
      #       ];
      #       center = [
      #         {
      #           hideUnoccupied = false;
      #           id = "Workspace";
      #           labelMode = "none";
      #         }
      #       ];
      #       right = [
      #         {
      #           alwaysShowPercentage = false;
      #           id = "Battery";
      #           warningThreshold = 30;
      #         }
      #         {
      #           formatHorizontal = "HH:mm";
      #           formatVertical = "HH mm";
      #           id = "Clock";
      #           useMonospacedFont = true;
      #           usePrimaryColor = true;
      #         }
      #       ];
      #     };
      #   };
      #   # colorSchemes.predefinedScheme = "Monochrome";
      #   general = {
      #     # avatarImage = "/home/drfoobar/.face";
      #     radiusRatio = 0.2;
      #   };
      #   location = {
      #     monthBeforeDay = true;
      #     name = "Marseille, France";
      #   };
      # };
      # this may also be a string or a path to a JSON file,
      # but in this case must include *all* settings.
    };
  };
in
{
  options.dotfiles.desktop = {
    noctalia = {
      enable = mkEnableOption "Enable noctalia-shell";
    };
  };

  config = mkMerge [
    (mkIf (cfg.enable && cfg.wayland.enable && cfg.noctalia.enable) noctalia-shell)
  ];

  imports = [
    (import "${sources.noctalia-shell}/nix/home-module.nix")
  ];
}
