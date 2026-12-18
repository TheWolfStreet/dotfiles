{
  config,
  lib,
  username,
  ...
}: let
  hermesPath = /home/${username}/.hermes/nixos/hermes.nix;
in {
  # AMD Matisse/NVIDIA desktop.
  imports = [
    ./common.nix
    /etc/nixos/hardware-configuration.nix
    (import ../modules/system/hermes.nix {
      implementation =
        if builtins.pathExists hermesPath
        then hermesPath
        else null;
    })
  ];

  hardware = {
    amd.cpu.enable = true;
    nvidia = {
      enable = true;
      persistence.enable = true;
    };
  };

  boot = {
    extraModulePackages = [config.boot.kernelPackages.zenpower];
    kernelModules = ["zenpower"];
    blacklistedKernelModules = ["k10temp"];
  };

  gaming.enable = true;
  hermes.enable = true;
  virtualisation.enable = true;
  virtualisation.vmVariant.hermes.enable = lib.mkForce false;
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  networking.networkmanager.ensureProfiles.profiles.ethernet-default = {
    connection = {
      id = "Ethernet";
      type = "ethernet";
      interface-name = "eno1";
      autoconnect = true;
    };
    ipv4.method = "auto";
    ipv6.method = "disabled";
  };

  services.pipewire.wireplumber.extraConfig."99-matisse-auto-switch" = {
    "monitor.alsa.rules" = [
      {
        matches = [{"device.product.name" = "Starship/Matisse HD Audio Controller";}];
        actions.update-props = {
          "api.acp.auto-port" = true;
          "api.acp.auto-profile" = true;
        };
      }
    ];
  };

  home-manager.users.${username}.wayland.windowManager.hyprland.settings = {
    monitor = [
      {
        output = "HDMI-A-1";
        mode = "1920x1080@100";
        position = "0x0";
        scale = 1;
      }
    ];
    config.input.kb_layout = "us, ru";
  };
}
