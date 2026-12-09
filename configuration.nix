# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{ config, lib, pkgs, version, hostname, username, dotfiles_path, ... }:

{
  imports = [
    system/docker.nix
    system/networking.nix
    system/ssh.nix
    system/wsl.nix
  ];
  
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = version; # Did you read the comment?

  # Hostname
  networking.hostName = hostname;

  # Timezone
  time.timeZone = "America/Toronto";

  # Enable Nix flake
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  
  # User settings
  users.mutableUsers = false;
  # - passwd {name}
  # - mkpasswd -m sha-512
  users.users.${username} = {
    isNormalUser = true;
    hashedPasswordFile = "${dotfiles_path}/secrets/password";
    extraGroups = [
      "wheel"
      "docker" 
    ];
  };

  # Enable password
  security.sudo = {
    enable = true;
    wheelNeedsPassword = true;
  };

  # To install terraform
  nixpkgs.config.allowUnfree = true;

  # Allow unpatched/dynamic binaries to find shared libraries
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      openssl
      zlib
    ];
  };

  # Allow unpatched/dynamic binaries to find shared libraries in the user session
  environment.sessionVariables = {
    LD_LIBRARY_PATH = lib.makeLibraryPath [
      pkgs.openssl
      pkgs.zlib
    ];
  };

  # Sytem packages
  environment.systemPackages = with pkgs; [
    git
    gcc
    ansible
    python3
    neovim
    docker
    lazydocker
    powershell
    nettools
    termshark
    openssh
    openssl
    wget  # For vscode-server
    nodejs_24
    nodejs_26
  ];

  # vscode-server
  services.vscode-server.enable = true;

  # Allow vscode-server to find shared libraries
  systemd.services.vscode-server.environment = {
    LD_LIBRARY_PATH = lib.makeLibraryPath [
      pkgs.openssl
    ];
  };
}
