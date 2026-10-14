{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    proton-vpn
    wireguard-tools
    wireguard-ui
    openconnect-sso
    rustdesk
  ];

}
