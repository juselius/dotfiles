{
  pkgs,
  config,
  lib,
  ...
}:
with lib;
let
  cfg = config.dotfiles.desktop;
  hyprctl = getExe' pkgs.hyprland "hyprctl";
  dpms = action: "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";

  toMonitor =
    spec:
    listToAttrs (
      zipListsWith nameValuePair [ "output" "mode" "position" "scale" ] (map trim (splitString "," spec))
    );

  # wallpaper = builtins.fetchurl "https://github.com/vinceliuice/Fluent-gtk-theme/blob/Wallpaper/wallpaper-4k/Fluent-mountain-night.png?raw=true";
  wallpaper = "${pkgs.nixos-artwork.wallpapers.binary-blue}/share/backgrounds/nixos/nix-wallpaper-binary-blue.png";

  hyprland = {
    home.packages = with pkgs; [
      wev
      wl-clipboard
      wofi
      wofi-pass
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      settings = {
        monitor = map toMonitor cfg.hyprland.monitors;

        config = {
          general = {
            gaps_in = 0;
            gaps_out = 0;
            border_size = 2;
            "col.active_border" = {
              colors = [
                "rgba(33ccffee)"
                "rgba(00ff99ee)"
              ];
              angle = 45;
            };
            "col.inactive_border" = "rgba(595959aa)";
            resize_on_border = true;
            allow_tearing = false;
            layout = "master";
          };

          decoration = {
            rounding = 3;
            active_opacity = 1.0;
            inactive_opacity = 0.97;
            shadow = {
              enabled = true;
              range = 4;
              render_power = 3;
              color = "rgba(1a1a1aee)";
            };
            blur = {
              enabled = true;
              size = 3;
              passes = 1;
              vibrancy = 0.4696;
            };
          };

          animations.enabled = true;
          dwindle.preserve_split = true;

          master = {
            new_status = "inherit";
            mfact = 0.52;
          };

          input = with config.dotfiles.keyboard; {
            kb_layout = layout;
            kb_model = model;
            kb_options = concatStringsSep "," options;
            follow_mouse = 1;
            sensitivity = 0;
            touchpad.natural_scroll = false;
          };
        };

        curve._args = [
          "myBezier"
          {
            type = "bezier";
            points = [
              [
                0.05
                0.9
              ]
              [
                0.1
                1.05
              ]
            ];
          }
        ];

        animation =
          mapAttrsToList
            (
              leaf: opts:
              {
                inherit leaf;
                enabled = true;
                bezier = "default";
              }
              // opts
            )
            {
              windows = {
                speed = 7;
                bezier = "myBezier";
              };
              windowsOut = {
                speed = 7;
                style = "popin 80%";
              };
              border.speed = 10;
              borderangle.speed = 8;
              fade.speed = 7;
              workspaces.speed = 6;
            };

        window_rule = [
          {
            match.class = "^(.*)$";
            suppress_event = "maximize";
          }
          {
            match.class = "^(google-chrome|firefox|ferdium)$";
            opacity = "1.0 override 1.0 override 1.0 override";
          }
          {
            match.class = "^(gcr-prompter)$";
            stay_focused = true;
          }
        ];
      };

      extraConfig = ''
        local mod = "SUPER"
        local lock = "noctalia msg session lock"
        local grimblast = "${getExe pkgs.grimblast}"

        hl.on("hyprland.start", function()
          hl.exec_cmd("noctalia")
          hl.exec_cmd("${hyprctl} setcursor Vanilla-DMZ ${toString cfg.cursorSize}")
        end)

        local function bind(keys, dsp, opts)
          hl.bind(mod .. " + " .. keys, dsp, opts)
        end

        bind("return", hl.dsp.exec_cmd("${getExe pkgs.ghostty}"))
        bind("SHIFT + Q", hl.dsp.window.close())
        bind("SHIFT + E", hl.dsp.exec_cmd("noctalia msg session logout"))
        bind("SHIFT + N", hl.dsp.exec_cmd("${getExe pkgs.nautilus}"))
        bind("V", hl.dsp.window.float({ action = "toggle" }))
        bind("F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
        bind("D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
        bind("SHIFT + D", hl.dsp.exec_cmd("${getExe pkgs.wofi-pass} -c -s"))
        bind("W", hl.dsp.group.toggle())
        bind("SHIFT + L", hl.dsp.exec_cmd(lock))
        bind("Print", hl.dsp.exec_cmd(grimblast .. " copy area"))
        bind("SHIFT + Print", hl.dsp.exec_cmd(grimblast .. " savecopy area"))

        for _, dir in ipairs({ "left", "down", "up", "right" }) do
          bind(dir, hl.dsp.focus({ direction = dir }))
          bind("SHIFT + " .. dir, hl.dsp.window.move({ direction = dir, group_aware = true }))
        end

        bind("Tab", hl.dsp.window.cycle_next())
        bind("Tab", hl.dsp.group.next())

        bind("SPACE", function()
          local layout = hl.get_config("general.layout")
          hl.config({ general = { layout = layout == "master" and "dwindle" or "master" } })
        end)
        bind("SHIFT + SPACE", hl.dsp.layout("orientationnext"))

        for i = 1, 10 do
          local key = i % 10
          bind(key, hl.dsp.focus({ workspace = i, on_current_monitor = true }))
          bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
        end

        bind("S", hl.dsp.workspace.toggle_special("magic"))
        bind("SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

        bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
        bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
        bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
        bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

        for key, cmd in pairs({
          XF86MonBrightnessUp = "brightnessctl set +10%",
          XF86MonBrightnessDown = "brightnessctl set 10%-",
          XF86AudioMute = "pactl set-sink-mute @DEFAULT_SINK@ toggle",
          XF86AudioRaiseVolume = "pactl set-sink-volume @DEFAULT_SINK@ +10%",
          XF86AudioLowerVolume = "pactl set-sink-volume @DEFAULT_SINK@ -10%",
        }) do
          hl.bind(key, hl.dsp.exec_cmd(cmd), { repeating = true })
        end

        hl.bind("switch:Lid Switch", hl.dsp.exec_cmd(lock), { locked = true })
      '';
    };

    programs = {
      hyprlock = {
        enable = false;
        settings = {
          general = {
            disable_loading_bar = false;
            grace = 10;
            hide_cursor = true;
            no_fade_in = false;
          };

          background = [
            {
              path = "${pkgs.nixos-artwork.wallpapers.binary-black}/share/backgrounds/nixos/nix-wallpaper-binary-black.png";
              # path = "screenshot";
              blur_passes = 2;
              blur_size = 2;
            }
          ];

          input-field = [
            {
              size = "300, 50";
              position = "0, -10";
              monitor = "";
              dots_center = true;
              fade_on_empty = false;
              font_color = "rgb(202, 211, 245)";
              inner_color = "rgb(91, 96, 120)";
              outer_color = "rgb(24, 25, 38)";
              outline_thickness = 5;
              placeholder_text = ''
                <span foreground="##cad3f5">Enter password...</span>
              '';
              shadow_passes = 1;
            }
          ];

          label = [
            {
              position = "-130, -70";
              halign = "right";
              valign = "top";
              font_size = 70;
              text = "cmd[update:1000] echo \"<span foreground='white'>$(date +\"%T\")</span>\"";
            }
          ];
        };
      };
    };

    services = {
      # Notification engine using gnome
      swaync.enable = false;
      hyprpolkitagent.enable = true;

      # For sleeping Zzz
      hypridle = {
        enable = true;
        settings = {
          general = {
            ignore_dbus_inhibit = false;
            # lock_cmd = "pidof hyprlock || ${pkgs.hyprlock}/bin/hyprlock";
            lock_cmd = "~/.nix-profile/bin/noctalia msg session lock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = dpms "on";
          };

          listener = [
            {
              timeout = 900;
              on-timeout = "loginctl lock-session";
            }

            {
              timeout = 1200;
              on-timeout = dpms "off";
              on-resume = dpms "on";
            }
          ];
        };
      };

      hyprpaper =
        # TODO: Expose wallpapers as option
        let
          #mosaic = $"{pkgs.nix-artwork.wallpapers.mosaic-blue}/share/backgrounds/nixos/nix-wallpaper-mosaic-blue.png";
          inherit wallpaper;
        in
        {
          enable = false;
          settings = {
            ipc = "on";
            splash = false;
            splash_offset = 2;

            preload = [ wallpaper ];

            wallpaper = [ ",${wallpaper}" ];
          };
        };
    };
  };
in
{
  options.dotfiles.desktop = {
    hyprland = {
      enable = mkEnableOption "Enable Hyprland";
      monitors = mkOption {
        type = types.listOf types.str;
        default = [ ", preferred, 0x0, 1.0" ];

      };
    };
  };

  config = mkMerge [
    (mkIf cfg.hyprland.enable hyprland)
  ];
}
