{
  lib,
  pkgs,
  username,
  stateVersion,
  ...
}:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = stateVersion;

  programs.zsh.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "docker"
      "wheel"
    ];
  };

  wsl = {
    enable = true;
    defaultUser = username;

    # Expose USB/IP and core utilities for usbipd-win integration
    usbip.enable = true;
    extraBin = [
      { src = "${lib.getExe' pkgs.coreutils-full "ls"}"; }
      { src = "${lib.getExe' pkgs.coreutils-full "cat"}"; }
      { src = "${lib.getExe pkgs.bash}"; }
      { src = "${lib.getExe' pkgs.linuxPackages.usbip "usbip"}"; }
    ];
  };

  # Override wsl-mnt-guard as a no-op (verify if still needed on future NixOS-WSL updates)
  systemd.services.wsl-mnt-guard.serviceConfig.ExecStart = [
    ""
    "${pkgs.coreutils}/bin/true"
  ];

  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    devcontainer
    usbutils
  ];

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    # Accept routes advertised by Tailscale subnet routers
    extraSetFlags = [ "--accept-routes=true" ];
  };
}
