# Podman - An open source container tool - Alternative to docker
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    podman         # Container runtime
    podman-tui     # Terminal UI for Podman
    podman-compose # Docker Compose compatibility
  ];

  # Podman configuration for rootless containers
  virtualisation.podman = {
      enable = true;
      # dockerCompat disabled: conflicts with virtualisation.docker (see modules/docker.nix)
      defaultNetwork.settings.dns_enabled = true;
    };
}
