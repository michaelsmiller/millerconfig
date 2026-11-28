# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

# { config, pkgs, pkgs-unfree, inputs, ... }:
{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix # generated
    # inputs.nixos-hardware.nixosModules.framework-16-7040-amd # TODO: pull out
    inputs.disko.nixosModules.disko ./disko-config.nix # disk configuration
    inputs.nixcord.nixosModules.nixcord
  ];

  system.stateVersion = "26.05"; # default values, we override these in this file
  nix.settings.experimental-features = [ "nix-command" "flakes" ]; # needed for flakes
  nix.channel.enable = false; # channels are unused with flakes; <nixpkgs> still resolves to the flake's nixpkgs
  nixpkgs.config.allowUnfree = true;

  # services.fwupd.enable = true; # Recommended for updating Linux firmware (required for Framework)

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  # networking.hostName = "hydrogen";
  networking.hostName = "genghis";


  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Nvidia
  hardware.graphics.enable = true;
  hardware.nvidia = {
    # package = pkgs-unfree.linuxPackages.nvidiaPackages.stable;
    package = pkgs.linuxPackages.nvidiaPackages.stable;

    modesetting.enable = true; # need kernel modesetting
    powerManagement.enable = true; # Saves VRAM to /tmp when sleeping
    open = true; # use open source kernel module
    nvidiaSettings = true;
  };
  boot.kernelParams = [ "module_blacklist=amdgpu" ]; # If there are black screen issues, maybe this will fix it

  # No hibernation: the NVIDIA GPU firmware crashes on every resume from it, see
  # https://github.com/NVIDIA/open-gpu-kernel-modules/issues/1117
  # KDE falls back to plain suspend. Remove this once a driver update fixes it.
  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowSuspendThenHibernate = "no";
    AllowHybridSleep = "no";
  };

  # Pin the monitor's resolution and refresh rate at every login. KDE otherwise keeps the
  # mode in ~/.config/kwinoutputconfig.json and can fall back to the monitor's preferred 60Hz.
  # Mode names come from `kscreen-doctor -o`.
  systemd.user.services.fix-display-mode = {
    description = "Pin monitor resolution and refresh rate";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "plasma-kwin_wayland.service" ];
    path = [ pkgs.kdePackages.libkscreen pkgs.jq ];
    script = ''
      # Whichever output the (single) monitor is plugged into, e.g. DP-1 or HDMI-A-1
      out=$(kscreen-doctor -j | jq -er '[.outputs[] | select(.connected and .enabled)][0].name')
      # 120 fps lead to too much power draw in some games, just gonna cap it for now.
      # kscreen-doctor "output.$out.mode.3840x2160@120"
      kscreen-doctor "output.$out.mode.3840x2160@60"
      # Fixed refresh rate instead of variable; delete this line to let KDE decide
      kscreen-doctor "output.$out.vrrpolicy.never" || true
    '';
    serviceConfig = {
      Type = "oneshot";
      # KWin may not be answering yet right at login
      Restart = "on-failure";
      RestartSec = 2;
    };
    startLimitBurst = 5;
    startLimitIntervalSec = 60;
  };



  services.xserver = {
    enable = true;

    xkb = {
      # keyboard layout
      layout = "us";
      variant = "";
    };
    videoDrivers = ["nvidia"]; # not sure if this is necessary
  };


  # Wayland / Plasma

  services.desktopManager.plasma6 = {
    enable = true;
    enableQt5Integration = false;
  };
  services.displayManager = {
    defaultSession = "plasma";
    sddm = {
      enable = true;
      wayland.enable = true;
    };
  };


  # Hyperland

  # hardware.opengl.enable = true;
  # programs.hyprland = {
  #   enable = true;
  #   xwayland.enable = true;
  # };
  # xdg.portal = {
  #   enable = true;
  #   extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  # };


  environment.variables = {
    __NV_DISABLE_EXPLICIT_SYNC=1; # Needed for OBS + WL + Nvidia to work properly
    NIXOS_OZONE_WL=1; # hints electron apps to use WL
    WLR_NO_HARDWARE_CURSORS=1;
  };


  # services.libinput.enable = true; # touchpad input
  # services.touchegg.enable = true; # finger gestures on touch-pad

  # This is necessary to interact with a specific STM32 microchip
  # My user needs write access to flash code to it and by default
  # only root can do that
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374b", MODE="0666"
  '';

  # Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  environment.systemPackages = with pkgs; [
    lf # directory search thing in terminal
    wget # required for a ton of shit

    #### Laptop stuff
    # touchegg
    # gnomeExtensions.x11-gestures 
    # framework-tool
    # fw-ectool

    # development
    gdb
    clang # for jai
    gnumake # make
    usbutils # lsusb
    gcc-arm-embedded
    screen # for serial port listening

    # Wayland
    wl-clipboard

    # Hyprland
    # waybar
    # dunst # notification daemon
    # # libnotify # possibly also necessary for notifications?
    # hyprpolkitagent # what is going on

    # steam related
    mangohud # performance monitoring
    protonup-qt # installing custom proton versions

    v4l-utils

    # OBS launcher override: starts OBS through kde-inhibit, so the system doesn't
    # sleep, turn the screen off or lock for as long as OBS is open. Same desktop
    # file as the stock one with only Exec changed; hiPrio makes it win over the
    # copy shipped in the obs-studio package.
    (lib.hiPrio (runCommand "obs-studio-inhibit-launcher" { } ''
      install -Dm644 ${config.programs.obs-studio.package}/share/applications/com.obsproject.Studio.desktop \
        -t $out/share/applications
      substituteInPlace $out/share/applications/com.obsproject.Studio.desktop \
        --replace-fail "Exec=obs" "Exec=${kdePackages.kde-cli-tools}/bin/kde-inhibit --power --screenSaver obs"
    ''))
  ];

  # Steam
  programs.steam = {
    # package = pkgs-unfree.steam;
    package = pkgs.steam;
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };


  # vim
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };



  # FHS stuff, for software development
  services.envfs.enable = true; # envfs fills out local variables
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      zlib
      zstd
      util-linux
      libGL
      glibc
      libx11

      llvmPackages.libclang
      libcxx

      cairo
      freetype
    ];
  };

  environment.etc = {
    "ld.so.conf" = {
      # nix-ld puts symlinks of libraries we add in the specific folder below.
      # The jai compiler checks /etc/ld.so.conf for where to look for libraries
      # first, so the easiest place to make sure it finds them is to create this file
      text = ''
        /run/current-system/sw/share/nix-ld/lib
      '';
    };
  };


  # User settings and packages
  users.users.michael = {
    isNormalUser = true;
    description = "Michael Miller";
    extraGroups = [ "networkmanager" "wheel" "dialout" "video" "audio" ];
    packages = with pkgs; [
      # terminal utilities
      fzf
      unzip
      zip
      xclip
      git
      htop
      tmux
      tree
      foot
      claude-code

      # programs
      inkscape
      brave
      spotify
      libreoffice # word, powerpoint
    ];
  };

  # Discord
  programs.nixcord = {
    enable = true;
    user = "michael"; # whose home directory the config gets written to

    discord = {
      # one of these two:
      vencord.enable = true;
      # equicord.enable = true;
    };

    vesktop.enable = true;

    # Stream quality: lifts the SDP bitrate cap and starts streams at 2500kbps
    # instead of 300kbps. On by default upstream, but nixcord writes it as
    # disabled unless enabled here.
    config.plugins.webScreenShareFixes.enable = true;

    # Alternative to try if streams still go soft: Equibop + EquibopStreamFixes,
    # which pins the max bitrate (~10Mbps at 1080p30) regardless of how small
    # viewers' tiles are. To switch, comment out `vesktop.enable` above and
    # uncomment the two lines below (webScreenShareFixes applies to both).
    # Notes: Equibop/Equicord compile locally (not in cache.nixos.org), it uses
    # a fresh ~/.config/equibop (log in again), and 1080/30 must be picked once
    # in the Go Live picker or the plugin falls back to 720p30.
    # equibop.enable = true;
    # equibopConfig.plugins.equibopStreamFixes.enable = true;
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
    ];

    package = pkgs.obs-studio.override {
      cudaSupport = true;
    };
  };

  programs.firefox = {
    enable = true;
    package = pkgs.wrapFirefox inputs.firefox.packages.${pkgs.stdenv.hostPlatform.system}.firefox-nightly-bin.unwrapped { };

    policies = {
      # Keys must be the extension's real ID (see about:support)
      ExtensionSettings = {
        "*".installation_mode = "blocked"; # blocks addons except for those here
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        # ImprovedTube
        "{3c6bf0cc-3ae2-42fb-9993-0d33104fdcaf}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/youtube-addon/latest.xpi";
          installation_mode = "force_installed";
        };
        # LeechBlock NG
        "leechblockng@proginosko.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/leechblock-ng/latest.xpi";
          installation_mode = "force_installed";
          # TODO: Add youtube config here
        };
      };
      AppAutoUpdate = false;
      DisablePocket = true;
      FirefoxHome = {
        Pocket = false;
        Snippets = false;
      };
      UserMessaging = {
        ExtensionRecommendations = false;
        SkipOnboarding = true;
      };
    };

    # about:config values, applied on every startup but still changeable within a session
    preferencesStatus = "user";
    preferences = {
      "gfx.color_management.native_srgb" = true;

      # nightly-only
      "sidebar.revamp" = true; # Not sure what this means
      "sidebar.verticalTabs" = true; # sidebar tabs instead of horizontal
      "sidebar.main.tools" = "syncedtabs"; # just have a button for synced tabs
    };
  };
}
