{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./cachix/cachix.nix
    inputs.umbriel.nixosModules.default
  ];

  #  stylix = {
  #    enable = true;
  #    polarity = "dark";
  #    opacity = {
  #      terminal = 0.95;
  #    };
  #   };

  # Appimage support
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Env
  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share"
  '';

  # Flake Support
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # EasyAntiCheat "experimental" support
  eacnix.enable = true;
  eacnix.boot.addToBootOrder = true;
  eacnix.vendor = "bazzite";
  eacnix.nvidia.enable = true;

  # Nvidia
  hardware.nvidia = {
    open = true;
    nvidiaSettings = true;
    videoAcceleration = true;
    modesetting.enable = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];

  # Programs
  programs.starship = {
    enable = true;
    settings = {
      username = {
        show_always = true;
      };
      hostname = {
        ssh_only = false;
      };
    };
  };

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    package = (
      pkgs.obs-studio.override {
        cudaSupport = true;
      }
    );
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-gstreamer
      obs-vkcapture
    ];
  };
  programs.steam.enable = true;
  programs.umbriel.enable = true;
  programs.driftwm.enable = true;
  programs.ssh.startAgent = true;
  services.gnome.gcr-ssh-agent.enable = false;
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # Portals
  xdg.portal = {
    enable = true;

    wlr = {
      enable = true;
      settings = {
        screencast = {
          chooser_type = "simple";
          chooser_cmd = "${pkgs.slurp}/bin/slurp -f '%o' -or";
          max_fps = 30;
          force_mod_linear = 1;
        };
      };
    };

    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # Bootloader
  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
  };

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    autoGenerateKeys.enable = true;
    autoEnrollKeys.enable = true;
  };

  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "video=DP-1:1920x1080@180" ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixlarp"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Enable networking
  # Set your time zone.
  time.timeZone = "Europe/Warsaw";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "pl2";

  # Greeter
  services.displayManager.ly.enable = true;

  # DE/WM x11
  services.xserver = {
    enable = true;
    autoRepeatDelay = 400;
    autoRepeatInterval = 55;
  };
  services.xserver.desktopManager.xfce.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."suika" = {
    isNormalUser = true;
    description = "suika";
    extraGroups = [
      "input"
      "plugdev"
      "networkmanager"
      "wheel"
      "libvirtd"
      "video"
    ];
    packages = with pkgs; [ ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.nvidia.acceptLicense = true;

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    vim
    wget
    dnsmasq
    neovim
    fastfetch
    pfetch
    git
    efibootmgr
    vesktop
    xauth
    xorg-server
    wine
    easyeffects
    firefox
    gamescope
    gamemode
    bat
    ntfs3g
    nixd
    kew
    rmpc
    mpc
    mpd
    nixfmt
    nicotine-plus
    rsync
    kitty
    nmap
    telegram-desktop
    caprine-bin
    zerotierone
    wireshark
    discord-canary
    fuzzel
    btop
    cmatrix
    python3
    bubblewrap
    qdirstat
    heroic
    sbctl
    vinegar
    inkscape
    smartmontools
    polkit_gnome
    polkit
    qdiskinfo
    aria2
    transmission_4-gtk
    nwg-look
    usbutils
    lutris
    nodejs
    grsync
    android-file-transfer
    unzip
    unrar
    p7zip
    gimp
    gnome-themes-extra
    wl-clipboard
    grim
    slurp
    libreoffice
    prismlauncher
    parsec-bin
    starship
    obsidian
    mpd-mpris
    musicpresence
    mpdscribble
    cava
    tree
    matugen
    yazi
    awww
    peaclock
    lavat
    pipes
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
    packages = [
      "me.amankhanna.opendeck"
      "org.vinegarhq.Sober"
      "me.amankhanna.opendeck"
      "sh.ppy.osu"
      "com.epicgames.launcher"
    ];
    overrides = {
      settings = {
        "org.vinegarhq.Sober" = {
          Context.filesystems = [
            "xdg-run/app/com.discordapp.Discord:create"
            "xdg-run/discord-ipc-0"
          ];
        };
      };
    };

    update.onActivation = true;
  };

#  Services

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  # gnome polkit
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };
  security.polkit.enable = true;
  # audio service
  services.pipewire = {
    enable = true; # if not already enabled
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment the following
    #jack.enable = true;
  };

# Networking
  networking.networkmanager.enable = true;

  # Bridge
  networking = {
    useDHCP = false;
    bridges = {
      "br0" = {
        interfaces = [ "enp42s0" ];
      };
    };

    interfaces.br0 = {
      ipv4.addresses = [
        {
          address = "192.168.100.100";
          prefixLength = 24;
        }
      ];
    };

    defaultGateway = "192.168.100.1";
    nameservers = [ "192.168.100.50" ];
  };

  # VPN conf
  services.zerotierone = {
    enable = true;
    joinNetworks = [ "a581878f7da52da7" ];
  };

  # Open ports in the firewall.
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      2234
      51234
    ];
    allowedUDPPorts = [ 51234 ];
  };

  # windows disk mount
  fileSystems."/home/suika/windows" = {
    device = "/dev/disk/by-uuid/EE3AD89A3AD860DF";
    fsType = "ntfs-3g";
    options = [
      "defaults"
      "nofail"
      "uid=1000"
      "gid=100"
      "dmask=0022"
      "fmask=0133"
      "windows_names"
    ];
  };

  # Disable suspend of Toslink output to prevent audio popping.
  services.pipewire.wireplumber.extraConfig."99-disable-suspend" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "node.name" = "alsa_input.usb-3142_fifine_Microphone-00.analog-stereo";
          }
          {
            "node.name" = "alsa_output.pci-0000_2d_00.4.analog-stereo";
          }
        ];
        actions = {
          update-props = {
            "session.suspend-timeout-seconds" = 0;
          };
        };
      }
    ];
  };
  security.rtkit.enable = true;
  system.stateVersion = "26.05"; # Did you read the comment?

  services.udev.extraRules = ''
    # Ajazz AKP03 / Mirabox N3
    SUBSYSTEM=="usb", ATTRS{idVendor}=="0300", ATTRS{idProduct}=="3002", MODE="0666", TAG+="uaccess"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="0300", ATTRS{idProduct}=="3002", MODE="0666", TAG+="uaccess"
    KERNEL=="hidraw*", ATTRS{idVendor}=="0300", ATTRS{idProduct}=="3002", MODE="0666", TAG+="uaccess"
  '';
}
