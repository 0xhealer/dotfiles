# The whole system. Configs in configs/ are copied into $HOME by nix/install.sh (copies, so apps can still write to them).
{
  pkgs,
  inputs,
  host,
  user,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  spicePkgs = inputs.spicetify-nix.legacyPackages.${system};
in
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = host;
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "docker" ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  # desktop: niri + Noctalia (niri's config starts noctalia), Noctalia greeter on greetd
  programs.niri.enable = true;
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true; # NetworkManager, bluetooth, UPower, power profiles
  };
  services.displayManager.noctalia-greeter.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  fonts.packages = with pkgs; [
    maple-mono.NF
    nerd-fonts.symbols-only
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # Spotify with Spicetify (text theme, Kanagawa Wave)
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.text;
    customColorScheme = {
      accent = "7E9CD8";
      accent-active = "7E9CD8";
      accent-inactive = "181820";
      banner = "7E9CD8";
      border-active = "7E9CD8";
      border-inactive = "54546D";
      header = "C8C093";
      highlight = "2A2A37";
      main = "181820";
      notification = "7FB4CA";
      notification-error = "E46876";
      subtext = "C8C093";
      text = "DCD7BA";
    };
  };

  # Inkdrop is not in nixpkgs: installed from Flathub on boot (no-op once it is there)
  services.flatpak.enable = true;
  systemd.services.inkdrop-flatpak = {
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    serviceConfig.Type = "oneshot";
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
      flatpak install --system --noninteractive --or-update flathub app.inkdrop.Inkdrop
    '';
  };
  virtualisation.docker.enable = true; # Docker Desktop is not packaged; Docker Engine instead
  programs.nix-ld.enable = true; # prebuilt binaries (pip, npm)

  environment.systemPackages =
    with pkgs;
    [
      # shell and CLI
      git gh curl wget unzip zip p7zip jq ripgrep fd bat eza fzf zoxide htop fastfetch starship tmux
      # Neovim with the servers and debuggers its config expects
      neovim tree-sitter gcc gnumake gdb lldb clang-tools basedpyright lua-language-server typescript-language-server
      python3 nodejs go
      # desktop
      ghostty fuzzel luciole xwayland-satellite wl-clipboard grim slurp brightnessctl playerctl libnotify pavucontrol
      adw-gtk3 papirus-icon-theme
    ]
    ++ [
      inputs.helium.packages.${system}.default
      inputs.claude-desktop.packages.${system}.default
    ];

  # the release this machine was installed from (nix/install.sh copies it from /etc/nixos); never change it afterwards
  system.stateVersion = "26.11";
}
