{ config, lib, pkgs, pkgs-stable, ... }:

{
  environment.systemPackages = with pkgs; [
    firefox
    vivaldi
  ];

  programs.firefox = {
    enable = true;
    package = pkgs.firefox;

    languagePacks = [ "en-GB" "nb-NO" ];

    preferences = {
      "privacy.resistFingerprinting" = true;
    };

    policies = {
      DisableTelemetry = true;
    };
  };

  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "x-scheme-handler/about" = "firefox.desktop";
    "x-scheme-handler/unknown" = "firefox.desktop";
  };

  # Enable Lightweight selfhosted Firefox Send alternative without public upload
  # services.gokapi.enable = true;
}
