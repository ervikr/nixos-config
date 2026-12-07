{ pkgs, pkgs-stable, ... }:

{
  environment.systemPackages = [
    pkgs.proton-vpn
    pkgs.wireguard-tools
    pkgs.wireguard-ui
    pkgs-stable.rustdesk
    pkgs-stable.parsec-bin
  ];
}
