{ pkgs, pkgs-stable, ... }:

{
  environment.systemPackages = [
    pkgs.proton-vpn
    pkgs.wireguard-tools
    pkgs.wireguard-ui
    pkgs.openconnect-sso
    pkgs-stable.rustdesk
    pkgs-stable.parsec-bin
  ];
}
