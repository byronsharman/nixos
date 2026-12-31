# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, inputs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "billy"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  # Set your time zone.
  time.timeZone = "America/Denver";

  virtualisation = {
    containers.enable = true;
    podman = {
      enable = true;
      # required for containers under podman-compose to be able to talk to each other
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_COLLATE = "C.UTF-8"; # prevents `ls -a` from sorting files starting with . weirdly
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "3l";
  };
  console.useXkbConfig = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.byron = {
    isNormalUser = true;
    description = "Byron";
    extraGroups = [
      "networkmanager"
      "podman"
      "wheel"
    ];
    packages = with pkgs; [];
    shell = pkgs.fish;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    (final: prev: {
      linux-firmware = inputs.nixpkgs-firmware.legacyPackages.${prev.stdenv.hostPlatform.system}.linux-firmware;
    })
  ];

  fonts.packages = with pkgs; [ adwaita-fonts nerd-fonts.symbols-only ];

  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    bat
    brightnessctl
    btop
    fd
    file
    file-roller
    firefox
    git
    google-chrome
    loupe
    man-pages
    nautilus
    neovim
    numbat
    papers
    ptyxis
    ripgrep
    tree
    unzip
    vim
    wl-clipboard
    xwayland-satellite
    zip
  ];

  environment.gnome.excludePackages = (with pkgs; [
    cheese
    epiphany
    geary
    gnome-calendar
    gnome-characters
    gnome-connections
    gnome-contacts
    gnome-disk-utility
    gnome-font-viewer
    gnome-logs
    gnome-maps
    gnome-music
    gnome-tour
    gnome-weather
    seahorse
    simple-scan
    snapshot
    totem
    yelp
  ]);

  programs.dux-search = {
    enable = true;
    systemd = {
      enable = true;
      target = "graphical-session.target";  # Only start in graphical sessions
    };
  };
  programs.dux-shell.enable = true;
  programs.fish.enable = true;
  programs.niri.enable = true;
  programs.nix-ld.enable = true;

  xdg.mime.defaultApplications = {
    "application/pdf" = "org.gnome.Papers.desktop";
    "image/*" = "org.gnome.Loupe.desktop";
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  systemd.tmpfiles.rules = [
    "Z /sys/class/powercap/intel-rapl:0/energy_uj 0444 root root - -"
  ];

  # used by pipewire to get realtime priority
  security.rtkit.enable = true;

  services = {
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;   # opens UDP 5353
    };

    mullvad-vpn = {
      enable = true;
      gui.enable = true;
    };

    openssh.enable = true;

    pipewire = {
      alsa.enable = true;
      enable = true;
      jack.enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
      extraConfig.pipewire."50-raop-discover" = {
        "context.modules" = [
          { name = "libpipewire-module-raop-discover"; }
        ];
      };
    };

    power-profiles-daemon.enable = true;

    resolved = {
      enable = true;
      settings.Resolve.MulticastDNS = "no";
    };

    upower.enable = true;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
